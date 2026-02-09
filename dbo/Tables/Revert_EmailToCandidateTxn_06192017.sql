CREATE TABLE [dbo].[Revert_EmailToCandidateTxn_06192017] (
    [EmailToCandidateTxnID] INT              NOT NULL,
    [oldCandidateid]        INT              NULL,
    [NewCandidateid]        INT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Revert_EmailToCandidateTxn_06192017_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

