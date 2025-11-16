import { useState, useEffect } from 'react'
import axios from 'axios'
import { FaPlus, FaTrash, FaCheck, FaServer, FaDatabase } from 'react-icons/fa'
import './App.css'

const API_URL = import.meta.env.VITE_API_URL || '/api'

function App() {
  const [tasks, setTasks] = useState([])
  const [newTask, setNewTask] = useState('')
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [healthInfo, setHealthInfo] = useState(null)

  // Charger les tâches au montage
  useEffect(() => {
    fetchTasks()
    fetchHealth()
  }, [])

  const fetchTasks = async () => {
    try {
      setLoading(true)
      const response = await axios.get(`${API_URL}/tasks`)
      setTasks(response.data)
      setError(null)
    } catch (err) {
      setError('Erreur lors du chargement des tâches')
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  const fetchHealth = async () => {
    try {
      const response = await axios.get(`${API_URL}/health`)
      setHealthInfo(response.data)
    } catch (err) {
      console.error('Health check failed:', err)
    }
  }

  const addTask = async (e) => {
    e.preventDefault()
    if (!newTask.trim()) return

    try {
      const response = await axios.post(`${API_URL}/tasks`, {
        title: newTask,
        completed: false
      })
      setTasks([...tasks, response.data])
      setNewTask('')
      setError(null)
    } catch (err) {
      setError('Erreur lors de l\'ajout de la tâche')
      console.error(err)
    }
  }

  const toggleTask = async (id) => {
    try {
      const task = tasks.find(t => t.id === id)
      const response = await axios.put(`${API_URL}/tasks/${id}`, {
        ...task,
        completed: !task.completed
      })
      setTasks(tasks.map(t => t.id === id ? response.data : t))
      setError(null)
    } catch (err) {
      setError('Erreur lors de la mise à jour')
      console.error(err)
    }
  }

  const deleteTask = async (id) => {
    try {
      await axios.delete(`${API_URL}/tasks/${id}`)
      setTasks(tasks.filter(t => t.id !== id))
      setError(null)
    } catch (err) {
      setError('Erreur lors de la suppression')
      console.error(err)
    }
  }

  return (
    <div className="app">
      <header className="app-header">
        <h1>📝 Todo App - Kubernetes Lab</h1>
        {healthInfo && (
          <div className="health-info">
            <span className="health-badge">
              <FaServer /> {healthInfo.environment || 'unknown'}
            </span>
            <span className="health-badge">
              <FaDatabase /> {healthInfo.database || 'disconnected'}
            </span>
            <span className="health-badge">
              Pod: {healthInfo.hostname || 'unknown'}
            </span>
          </div>
        )}
      </header>

      <main className="app-main">
        {error && (
          <div className="error-message">
            ⚠️ {error}
          </div>
        )}

        <form onSubmit={addTask} className="add-task-form">
          <input
            type="text"
            value={newTask}
            onChange={(e) => setNewTask(e.target.value)}
            placeholder="Ajouter une nouvelle tâche..."
            className="task-input"
          />
          <button type="submit" className="add-button">
            <FaPlus /> Ajouter
          </button>
        </form>

        {loading ? (
          <div className="loading">Chargement des tâches...</div>
        ) : (
          <div className="tasks-list">
            {tasks.length === 0 ? (
              <div className="empty-state">
                <p>Aucune tâche pour le moment.</p>
                <p>Ajoutez-en une ci-dessus ! 🚀</p>
              </div>
            ) : (
              tasks.map(task => (
                <div key={task.id} className={`task-item ${task.completed ? 'completed' : ''}`}>
                  <button
                    onClick={() => toggleTask(task.id)}
                    className="check-button"
                  >
                    <FaCheck />
                  </button>
                  <span className="task-title">{task.title}</span>
                  <button
                    onClick={() => deleteTask(task.id)}
                    className="delete-button"
                  >
                    <FaTrash />
                  </button>
                </div>
              ))
            )}
          </div>
        )}

        <div className="stats">
          <p>
            {tasks.filter(t => !t.completed).length} tâche(s) restante(s) sur {tasks.length} total
          </p>
        </div>
      </main>

      <footer className="app-footer">
        <p>Kubernetes DevOps Lab - 2025</p>
      </footer>
    </div>
  )
}

export default App
