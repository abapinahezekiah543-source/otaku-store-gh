import { Link, NavLink, Outlet } from 'react-router'

const navigationItems = [
  { label: 'Home', to: '/', end: true },
  { label: 'Shop', to: '/shop' },
  { label: 'Cart', to: '/cart' },
  { label: 'Account', to: '/account' },
]

function Layout() {
  return (
    <div className="min-h-screen bg-ink text-white">
      <header className="sticky top-0 z-10 border-b border-panel bg-ink">
        <div className="mx-auto max-w-5xl px-5 py-4">
          <Link aria-label="Otaku Store home" className="text-lg font-bold tracking-widest" to="/">
            OTAKU <span className="text-crimson">STORE</span>
          </Link>
        </div>
      </header>

      <main className="mx-auto max-w-5xl px-5 pb-28 pt-8">
        <Outlet />
      </main>

      <nav
        aria-label="Main navigation"
        className="fixed bottom-4 left-1/2 z-20 flex w-[calc(100%-2rem)] max-w-md -translate-x-1/2 items-center justify-around rounded-full border border-panel bg-panel p-2 shadow-lg"
      >
        {navigationItems.map(({ label, to, end }) => (
          <NavLink
            key={to}
            to={to}
            end={end}
            className={({ isActive }) =>
              `rounded-full px-4 py-2 text-sm font-medium transition-colors ${
                isActive ? 'bg-crimson text-white' : 'text-silver hover:text-white'
              }`
            }
          >
            {label}
          </NavLink>
        ))}
      </nav>
    </div>
  )
}

export default Layout