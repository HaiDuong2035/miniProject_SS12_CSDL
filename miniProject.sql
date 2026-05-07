-- Tạo database
create database miniProject;
use miniProject;

-- Tạo bảng users
create table users (
	user_id int primary key auto_increment,
    username varchar(50) unique not null,
    password varchar(255) not null,
    email varchar(100) unique not null,
    created_at datetime default(current_timestamp())
);

-- Tạo bảng posts
create table posts (
	post_id int primary key auto_increment,
    user_id int,
    foreign key (user_id) references users(user_id) on delete cascade, -- REQ-07: Xóa dữ liệu phân tầng
    content text not null,
    created_at datetime default(current_timestamp())
);

-- Tạo bảng comments
create table comments (
	comment_id int primary key auto_increment,
    post_id int,
    foreign key (post_id) references posts(post_id) on delete cascade,
    user_id int,
    foreign key (user_id) references users(user_id) on delete cascade, -- REQ-07: Xóa dữ liệu phân tầng
    content text not null,
    created_at datetime default(current_timestamp())
);

-- Tạo bảng friends
create table friends (
	user_id int,
    foreign key (user_id) references users(user_id) on delete cascade,
    friend_id int,
    foreign key (friend_id) references users(user_id) on delete cascade, -- REQ-07: Xóa dữ liệu phân tầng
    status varchar(20) check(status in ('pending','accepted')),
    primary key (user_id, friend_id),
    check (user_id != friend_id)
);

-- Tạo bảng likes
create table likes (
	user_id int,
    foreign key (user_id) references users(user_id) on delete cascade, -- REQ-07: Xóa dữ liệu phân tầng
    post_id int,
    foreign key (post_id) references posts(post_id) on delete cascade,
    primary key (user_id, post_id)
);

-- Thêm dữ liệu bảng users
INSERT INTO users(username,password, email) 
VALUES 
('Vu Anh Duc','123','vuanhduc@gmail.com'),
('Nguyen Hai Duong','123','haiduong@gmail.com'),
('Minh Hieu','123','minhhieu@gmail.com');

-- Thêm dữ liệu bảng posts
INSERT INTO posts(user_id, content) VALUES
(1, 'Hello world'),
(2, 'My first post'),
(3, 'Good morning');

-- Thêm dữ liệu bảng likes
INSERT INTO likes(user_id, post_id) VALUES
(2,1),
(3,1),
(1,2);

-- Thêm dữ liệu bảng comments
INSERT INTO comments(user_id, post_id, content) VALUES
(2,1,'Nice'),
(3,1,'Great'),
(1,2,'Cool');

-- Thêm dữ liệu bảng friends
INSERT INTO friends(user_id, friend_id, status) VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');

-- REQ-06: Tối ưu hóa Newsfeed
create index idx_post_created_at on posts (created_at);

-- REQ-01: Hiển thị hồ sơ người dùng an toàn
create view vw_UserInfo as
select user_id, username, email, created_at
from users;

select * from vw_UserInfo;

-- REQ-02: Báo cáo tương tác bài viết
create view vw_PostStatistics as
select
	p.post_id,
    p.content,
    u.username,
    count(l.user_id) as total_likes,
    count(c.comment_id) as total_comment
from posts p
inner join users u on u.user_id = p.user_id
left join likes l on l.post_id = p.post_id
left join comments c on c.post_id = p.post_id
group by p.post_id;

select * from vw_PostStatistics;

-- REQ-03: Đăng ký người dùng mới
delimiter //

create procedure register (
	in var_username varchar(50),
    in var_password varchar(255),
    in var_email varchar(100)
)

begin
	
    if var_email in (select email from users) then
		select 'Email đã được sử dụng';
	else
		insert into users (username, password, email) values (var_username, var_password, var_email);
	end if;

end //

delimiter ;

call register ('Nguyen Van Thai', 'thainguyen', 'passthai123');

-- REQ-04: Đăng bài viết mới 
delimiter //

create procedure newPost (
	in var_user_id int,
    in var_content text,
    out var_post_id int
)

begin
	
    insert into posts (user_id, content) values (var_user_id, var_content);
    set var_post_id = (
		select post_id
        from posts
        order by created_at desc
        limit 1
	);

end //

delimiter ;

set @newPostId = -1;

call newPost (2, 'Bai viet moi', @newPostId);

select @newPostId

-- REQ-05: Lấy danh sách bạn bè phân trang
delimiter //

create procedure listFriend (
	in var_user_id int,
    in var_limit int,
    in var_offset int
)

begin
	
    select u.username, u.email
    from friends f
    inner join users u on f.friend_id = u.user_id
    where f.user_id = var_user_id and f.status = 'accepted'
    limit var_limit
    offset var_offset;

end //

delimiter ;

call listFriend (1, 1, 1);

-- REQ-07: Xóa dữ liệu phân tầng
delete from users where user_id = 2;