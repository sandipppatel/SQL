CREATE TABLE [dbo].[Revert_candIDList] (
    [Rn]          INT              NULL,
    [CandidateId] INT              NOT NULL,
    [IsUpdate]    BIT              NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_Revert_candIDList_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

