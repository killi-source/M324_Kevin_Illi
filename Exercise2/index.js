export const sum = (a, b) => {
    return a + b
}
console.log('Sum: ', sum(1, 2))

const oldSchool = 5
if (oldSchool === 5) {
    console.log('loose comparison')
}

const age = 18
if (age < 18) {
    console.log('Your old!')
} else {
    console.log('Such a baby!')
}

if (process.env.NODE_ENV === 'development') {
    console.log('Development environment started')
    setInterval(() => {
        console.log('Application is running')
    }, 5000)
}
