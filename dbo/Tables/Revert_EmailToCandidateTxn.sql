CREATE TABLE [dbo].[Revert_EmailToCandidateTxn] (
    [EmailToCandidateTxnID] INT              NOT NULL,
    [oldCandidateid]        INT              NULL,
    [NewCandidateid]        INT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Revert_EmailToCandidateTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

