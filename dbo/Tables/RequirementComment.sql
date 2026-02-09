CREATE TABLE [dbo].[RequirementComment] (
    [RequirementCommentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]        INT              NOT NULL,
    [Comment]              VARCHAR (MAX)    NOT NULL,
    [UserID]               INT              NOT NULL,
    [CreatedDate]          DATETIME         DEFAULT (getdate()) NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_RequirementComment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementComment] PRIMARY KEY CLUSTERED ([RequirementCommentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementComment_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementComment_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementComment_RequirementID]
    ON [dbo].[RequirementComment]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[RequirementComment]
    ([Comment] LANGUAGE 1033)
    KEY INDEX [PK_RequirementComment]
    ON [RequirementSearchStringCatalog];


GO

