CREATE TABLE [dbo].[CareerStartTXN] (
    [CareerStartTXNID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserID]    INT              NOT NULL,
    [CareerStartDate]  DATETIME         NOT NULL,
    [CareerEndDate]    DATETIME         NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_CareerStartTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CareerStartTXN] PRIMARY KEY CLUSTERED ([CareerStartTXNID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CareerStartTXN_VeteranUserMaster] FOREIGN KEY ([VeteranUserID]) REFERENCES [dbo].[VeteranUserMaster] ([VeteranUserID])
);


GO

