CREATE TABLE [dbo].[RCCaseDetail] (
    [CasDetailID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CaseMasterID] INT              NOT NULL,
    [CaseStatusID] INT              NOT NULL,
    [Comments]     VARCHAR (500)    NULL,
    [CreatedBy]    INT              NOT NULL,
    [CreatedDate]  DATETIME         CONSTRAINT [DF_RCCaseDetail_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_RCCaseDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RCCaseDetail] PRIMARY KEY CLUSTERED ([CasDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RCCaseDetail_RCCaseMaster] FOREIGN KEY ([CaseMasterID]) REFERENCES [dbo].[RCCaseMaster] ([CaseMasterID])
);


GO

