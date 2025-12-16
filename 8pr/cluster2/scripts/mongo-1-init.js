db = db.getSiblingDB("admin");
db.createUser({
  user: "user1",
  pwd: "user1",
  roles: [ { role: "readWrite", db: "db1" } ]
});

db = db.getSiblingDB("db1");
db.data.insertMany([
  { name: "test0", value: Math.random() },
  { name: "test1", value: Math.random() }
]);
