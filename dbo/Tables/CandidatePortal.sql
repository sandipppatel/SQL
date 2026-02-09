CREATE TABLE [dbo].[CandidatePortal] (
    [PortalID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PortalName]     VARCHAR (50)     CONSTRAINT [DF_CandidatePortal_PortalName] DEFAULT ('') NOT NULL,
    [PortalResumeID] VARCHAR (250)    NULL,
    [CandidateID]    INT              NOT NULL,
    [CreatedBy]      INT              NULL,
    [CreatedDate]    DATETIME         DEFAULT (getdate()) NULL,
    [PortalNameID]   INT              NULL,
    [DateOfReferral] DATETIME         NULL,
    [ProfileUrl]     NVARCHAR (500)   NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_CandidatePortal_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [WorkSpaceID]    INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidatePortal] PRIMARY KEY CLUSTERED ([PortalID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidatePortal_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidatePortal_PortalNameMaster] FOREIGN KEY ([PortalNameID]) REFERENCES [dbo].[PortalNameMaster] ([PortalNameID]),
    CONSTRAINT [FK_CandidatePortal_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_PortalNameID_PortalResumeID_CreatedBy]
    ON [dbo].[CandidatePortal]([PortalNameID] ASC, [PortalResumeID] ASC, [CreatedBy] ASC)
    INCLUDE([CandidateID], [CreatedDate]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CandidatePortal_CandidateID]
    ON [dbo].[CandidatePortal]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO
ALTER INDEX [IX_CandidatePortal_CandidateID]
    ON [dbo].[CandidatePortal] DISABLE;


GO

CREATE NONCLUSTERED INDEX [IX_CandidatePortal_CompanyId]
    ON [dbo].[CandidatePortal]([CompanyID] ASC)
    INCLUDE([PortalID], [PortalResumeID], [CandidateID], [PortalNameID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_CandidatePortal_CreatedBy_PortalNameID]
    ON [dbo].[CandidatePortal]([CreatedBy] ASC, [PortalNameID] ASC)
    INCLUDE([PortalResumeID], [CandidateID], [CreatedDate]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidatePortal_PortalNameID]
    ON [dbo].[CandidatePortal]([PortalNameID] ASC)
    INCLUDE([CreatedDate], [PortalID], [CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_PortalNameID_CreatedDate]
    ON [dbo].[CandidatePortal]([PortalNameID] ASC, [CreatedDate] ASC)
    INCLUDE([CreatedBy]) WITH (FILLFACTOR = 95);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'It is consider as a UserId not a created by user, sothat it is refered to UserMaster', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidatePortal', @level2type = N'COLUMN', @level2name = N'CreatedBy';


GO

