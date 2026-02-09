CREATE TABLE [dbo].[OAuth2Identity] (
    [OAuth2IdentityID]  INT              IDENTITY (1, 1) NOT NULL,
    [UserID]            INT              NULL,
    [FirstName]         VARCHAR (250)    NOT NULL,
    [LastName]          VARCHAR (250)    NOT NULL,
    [Email]             VARCHAR (250)    NOT NULL,
    [Provider]          VARCHAR (25)     NOT NULL,
    [Picture]           NVARCHAR (MAX)   NULL,
    [AuthIdentity]      NVARCHAR (MAX)   NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CandidateMasterID] INT              NULL,
    CONSTRAINT [PK_OAuth2Identity] PRIMARY KEY CLUSTERED ([OAuth2IdentityID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OAuth2Identity_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

