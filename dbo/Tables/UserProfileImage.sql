CREATE TABLE [dbo].[UserProfileImage] (
    [UserProfileImageID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]             INT              NOT NULL,
    [FileName]           VARCHAR (300)    NULL,
    [FileExtension]      VARCHAR (10)     NULL,
    [FileType]           VARCHAR (255)    NULL,
    [FileContent]        VARBINARY (MAX)  NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_UserProfileImage_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]          INT              CONSTRAINT [DF_UserProfileImage_CompanyID] DEFAULT ((1)) NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserProfileImage] PRIMARY KEY CLUSTERED ([UserProfileImageID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

