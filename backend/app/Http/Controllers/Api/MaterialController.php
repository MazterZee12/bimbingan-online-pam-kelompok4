<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\Material;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

// F06: kelola materi (tutor), F07: akses dan unduh materi (siswa)
class MaterialController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    public function index(Request $request, ClassRoom $class)
    {
        $this->mustAccess($request, $class);

        return $this->ok($class->materials()->orderBy('meeting_no')->orderBy('id')->get());
    }

    public function show(Request $request, Material $material)
    {
        $this->mustAccess($request, $material->classRoom);

        return $this->ok($material);
    }

    public function store(Request $request, ClassRoom $class)
    {
        $this->mustManage($request, $class);
        $data = $request->validate($this->rules());

        if (! $request->hasFile('file') && empty($data['video_url'])) {
            throw ValidationException::withMessages(['file' => 'Isi file materi atau tautan video.']);
        }

        $attrs = Arr::except($data, ['file']);
        if ($request->hasFile('file')) {
            $file = $request->file('file');
            $attrs['file_path'] = $file->store("materials/{$class->id}", 'local');
            $attrs['file_name'] = $file->getClientOriginalName();
        }

        $material = $class->materials()->create($attrs);

        $this->notifier->toUsers(Enrollment::activeStudentIds($class->id), 'Materi baru', "{$material->title} ({$class->name})", [
            'type' => 'material',
            'class_id' => $class->id,
            'material_id' => $material->id,
        ]);

        return $this->ok($material, 201);
    }

    // Dapat dipanggil dengan POST multipart (bila mengganti file) atau PUT JSON
    public function update(Request $request, Material $material)
    {
        $this->mustManage($request, $material->classRoom);
        $data = $request->validate($this->rules(true));

        $attrs = Arr::except($data, ['file']);
        if ($request->hasFile('file')) {
            if ($material->file_path) {
                Storage::disk('local')->delete($material->file_path);
            }
            $file = $request->file('file');
            $attrs['file_path'] = $file->store("materials/{$material->class_id}", 'local');
            $attrs['file_name'] = $file->getClientOriginalName();
        }

        $material->update($attrs);

        return $this->ok($material->fresh());
    }

    public function destroy(Request $request, Material $material)
    {
        $this->mustManage($request, $material->classRoom);

        if ($material->file_path) {
            Storage::disk('local')->delete($material->file_path);
        }
        $material->delete();

        return $this->ok(null, 200, 'Materi dihapus.');
    }

    // F07: unduh file materi
    public function download(Request $request, Material $material)
    {
        $this->mustAccess($request, $material->classRoom);
        abort_unless(
            $material->file_path && Storage::disk('local')->exists($material->file_path),
            404,
            'File materi tidak ditemukan.'
        );

        return Storage::disk('local')->download($material->file_path, $material->file_name);
    }

    private function rules(bool $partial = false): array
    {
        return [
            'title' => array_merge($partial ? ['sometimes'] : [], ['required', 'string', 'max:200']),
            'description' => ['nullable', 'string', 'max:5000'],
            'meeting_no' => ['nullable', 'integer', 'min:1', 'max:200'],
            'video_url' => ['nullable', 'url', 'max:500'],
            'file' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png,doc,docx,ppt,pptx', 'max:10240'],
        ];
    }
}
