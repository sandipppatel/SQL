CREATE TABLE [dbo].[RCCaseMaster] (
    [CaseMasterID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]   INT              NOT NULL,
    [RCTeamMemberID]      INT              NOT NULL,
    [CurrentCaseStatusID] INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RCCaseMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RCCaseMaster] PRIMARY KEY CLUSTERED ([CaseMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RCCaseMaster_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_RCCaseMaster_UserMaster] FOREIGN KEY ([RCTeamMemberID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

