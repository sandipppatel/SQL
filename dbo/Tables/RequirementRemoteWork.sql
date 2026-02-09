CREATE TABLE [dbo].[RequirementRemoteWork] (
    [RequirementRemoteWorkID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [IsStartRemoteDueToCovid] BIT              NOT NULL,
    [CreateDate]              DATETIME         NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CompanyID]               TINYINT          NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementRemoteWork] PRIMARY KEY CLUSTERED ([RequirementRemoteWorkID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementRemoteWork_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_IsStartRemoteDueToCovid]
    ON [dbo].[RequirementRemoteWork]([IsStartRemoteDueToCovid] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_CompanyID]
    ON [dbo].[RequirementRemoteWork]([RequirementID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

