<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use App\Services\FirestoreSync;
use Illuminate\Http\Request;

// F02: kelola pengguna (admin)
class UserController extends Controller
{
    public function __construct(private FirestoreSync $forum)
    {
    }

    public function index(Request $request)
    {
        $q = User::with('role');

        if ($request->filled('role')) {
            $q->where('role_id', Role::idOf((string) $request->query('role')));
        }
        if ($request->filled('active')) {
            $q->where('is_active', $request->boolean('active'));
        }
        if ($request->filled('q')) {
            $s = '%'.$request->query('q').'%';
            $q->where(fn ($w) => $w->where('name', 'like', $s)->orWhere('email', 'like', $s));
        }

        return $this->ok($q->orderBy('name')->get());
    }

    public function show(User $user)
    {
        return $this->ok($user->load('role'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:100',
            'email' => 'required|email|max:150|unique:users,email',
            'role' => 'required|in:admin,tutor,siswa',
            'phone' => 'nullable|string|max:30',
        ]);

        $user = User::create([
            'name' => $data['name'],
            'email' => mb_strtolower($data['email']),
            'role_id' => Role::idOf($data['role']),
            'phone' => $data['phone'] ?? null,
            'is_active' => true,
        ]);

        return $this->ok($user->load('role'), 201, 'Akun terdaftar. Pengguna cukup masuk di aplikasi dengan email yang sama.');
    }

    public function update(Request $request, User $user)
    {
        $data = $request->validate([
            'name' => 'sometimes|required|string|max:100',
            'phone' => 'nullable|string|max:30',
            'role' => 'sometimes|required|in:admin,tutor,siswa',
        ]);

        if (isset($data['role'])) {
            abort_if($user->id === $request->user()->id, 422, 'Role akun sendiri tidak dapat diubah.');
            $data['role_id'] = Role::idOf($data['role']);
            unset($data['role']);
        }

        $user->update($data);

        if (isset($data['role_id'])) {
            $this->forum->syncUser($user->load('role'));
        }

        return $this->ok($user->load('role'));
    }

    // Aktifkan atau nonaktifkan akun
    public function setActive(Request $request, User $user)
    {
        $data = $request->validate(['is_active' => 'required|boolean']);
        abort_if($user->id === $request->user()->id && ! $data['is_active'], 422, 'Akun sendiri tidak dapat dinonaktifkan.');

        $user->update(['is_active' => $data['is_active']]);
        $this->forum->syncUser($user->load('role'));

        return $this->ok($user);
    }
}
