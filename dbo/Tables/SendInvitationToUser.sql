CREATE TABLE [dbo].[SendInvitationToUser] (
    [SendInvitationToUserId] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]              VARCHAR (50)     NOT NULL,
    [LastName]               VARCHAR (50)     NOT NULL,
    [Email]                  VARCHAR (255)    NOT NULL,
    [OrganizationName]       VARCHAR (200)    NULL,
    [UserTypeId]             INT              NOT NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_SendInvitationToUser_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [StatusId]               INT              NOT NULL,
    [IsFromPortal]           INT              NULL,
    [ActionTakenDate]        DATETIME         NULL,
    [InvitationCode]         VARCHAR (10)     NOT NULL,
    [Message]                VARCHAR (MAX)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SendInvitationToUser] PRIMARY KEY CLUSTERED ([SendInvitationToUserId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SendInvitationToUser_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

