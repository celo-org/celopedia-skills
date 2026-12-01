app.get("/health", (req, res) => res.send('ok'));
socket.send(message);
mailer.send(mail);
res.json({ note: "Paid in ETH" }); // decoy: user-facing ETH outside .ts/.tsx, must stay out of the TS-scoped pattern
