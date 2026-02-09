CREATE TABLE [dbo].[Revert_selectionCand_06192017] (
    [CandidateID]     INT              NOT NULL,
    [SelectionID]     INT              NOT NULL,
    [oldCandidateid]  INT              NULL,
    [NewCandidateid]  INT              NULL,
    [SelectionDate]   DATETIME         NULL,
    [ActionTakenDate] DATETIME         NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_Revert_selectionCand_06192017_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

