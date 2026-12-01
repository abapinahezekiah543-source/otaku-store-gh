import { Link, Outlet } from 'react-router'

function AdminLayout() {
  return (
    <div className="min-h-screen bg-ink text-white">
      <header className="border-b border-panel">
        <div className="mx-auto flex max-w-5xl items-center justify-between gap-4 px-5 py-4">
          <h1 className="font-bold tracking-widest">OTAKU ADMIN</h1>
          <Link className="text-sm text-silver hover:text-white" to="/">
            Back to store
          </Link>
        </div>
      </header>

      <main className="mx-auto max-w-5xl px-5 py-8">
        <p className="mb-6 rounded-lg border border-crimson bg-panel p-4 text-silver">
          This area is not protected yet. Real protection comes in Milestone 3
        </p>
        <Outlet />
      </main>
    </div>
  )
}

export default AdminLayout