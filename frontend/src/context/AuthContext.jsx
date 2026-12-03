import { createContext, useContext, useEffect, useState } from 'react';
import { api } from '../services/api';
const AuthContext = createContext(null);
export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => { try { return JSON.parse(localStorage.getItem('rove_user')); } catch { return null; } });
  useEffect(() => { if (localStorage.getItem('rove_token')) api('/auth/me').then(({user:u})=>{setUser(u);localStorage.setItem('rove_user',JSON.stringify(u));}).catch(()=>logout()); }, []);
  function login(result) { localStorage.setItem('rove_token',result.token);localStorage.setItem('rove_user',JSON.stringify(result.user));setUser(result.user); }
  function logout() { localStorage.removeItem('rove_token');localStorage.removeItem('rove_user');setUser(null); }
  return <AuthContext.Provider value={{user,login,logout}}>{children}</AuthContext.Provider>;
}
export const useAuth=()=>useContext(AuthContext);
