CREATE TABLE [dbo].[CustomerComplainActionDetail] (
    [CustomerComplainActionDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CustomerComplainRegisterID]     INT              NOT NULL,
    [RootCauseAnalysis]              VARCHAR (MAX)    NULL,
    [CorrectiveAction]               VARCHAR (MAX)    NULL,
    [DateOfCorrectiveAction]         DATETIME         NULL,
    [PreventativeAction]             VARCHAR (MAX)    NULL,
    [DateOfPreventativeAction]       DATETIME         NULL,
    [CreatedBy]                      INT              NOT NULL,
    [CreatedDate]                    DATETIME         CONSTRAINT [DF_CustomerComplainActionDetail_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [CustomerComplainStatusID]       INT              NOT NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_CustomerComplainActionDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerComplainActionDetail] PRIMARY KEY CLUSTERED ([CustomerComplainActionDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CustomerComplainActionDetail_CustomerComplainRegister] FOREIGN KEY ([CustomerComplainRegisterID]) REFERENCES [dbo].[CustomerComplainRegister] ([CustomerComplainRegisterID]),
    CONSTRAINT [FK_CustomerComplainActionDetail_CustomerComplainStatusMaster] FOREIGN KEY ([CustomerComplainStatusID]) REFERENCES [dbo].[CustomerComplainStatusMaster] ([CustomerComplainStatusID]),
    CONSTRAINT [FK_CustomerComplainActionDetail_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[CustomerComplainActionDetail]
    ([RootCauseAnalysis] LANGUAGE 1033, [CorrectiveAction] LANGUAGE 1033, [PreventativeAction] LANGUAGE 1033)
    KEY INDEX [PK_CustomerComplainActionDetail]
    ON [ClientMasterCatalog];


GO

