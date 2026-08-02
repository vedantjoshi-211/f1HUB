import { Routes, Route, Navigate } from 'react-router-dom';
import { useAuth } from './context/AuthContext';
import Sidebar from './components/Sidebar';
import TopBar from './components/TopBar';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import NewsManager from './pages/NewsManager';
import AddNews from './pages/AddNews';
import Notifications from './pages/Notifications';
import NavigationConfig from './pages/NavigationConfig';
import Users from './pages/Users';
import Settings from './pages/Settings';

// Protected layout with sidebar + topbar
const AdminLayout = ({ children }) => (
  <div className="flex h-screen bg-bg-primary overflow-hidden">
    <Sidebar />
    <div className="flex-1 flex flex-col overflow-hidden">
      <TopBar />
      <main className="flex-1 overflow-y-auto p-6">
        <div className="max-w-7xl mx-auto animate-fade-in">
          {children}
        </div>
      </main>
    </div>
  </div>
);

// Auth guard
const ProtectedRoute = ({ children }) => {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="h-screen flex items-center justify-center bg-bg-primary">
        <div className="flex flex-col items-center gap-4">
          <div className="w-12 h-12 spinner" />
          <p className="text-text-secondary text-sm font-semibold tracking-widest uppercase">
            Loading F1 HUB Admin...
          </p>
        </div>
      </div>
    );
  }

  if (!user) return <Navigate to="/login" replace />;
  return children;
};

const App = () => {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="h-screen flex items-center justify-center bg-bg-primary">
        <div className="w-12 h-12 spinner" />
      </div>
    );
  }

  return (
    <Routes>
      <Route
        path="/login"
        element={user ? <Navigate to="/" replace /> : <Login />}
      />
      <Route
        path="/"
        element={
          <ProtectedRoute>
            <AdminLayout><Dashboard /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/news"
        element={
          <ProtectedRoute>
            <AdminLayout><NewsManager /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/news/add"
        element={
          <ProtectedRoute>
            <AdminLayout><AddNews /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/news/edit/:id"
        element={
          <ProtectedRoute>
            <AdminLayout><AddNews /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/notifications"
        element={
          <ProtectedRoute>
            <AdminLayout><Notifications /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/navigation"
        element={
          <ProtectedRoute>
            <AdminLayout><NavigationConfig /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/users"
        element={
          <ProtectedRoute>
            <AdminLayout><Users /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/settings"
        element={
          <ProtectedRoute>
            <AdminLayout><Settings /></AdminLayout>
          </ProtectedRoute>
        }
      />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
};

export default App;
