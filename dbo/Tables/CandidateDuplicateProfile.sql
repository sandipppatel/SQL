CREATE TABLE [dbo].[CandidateDuplicateProfile] (
    [CandidateDuplicateProfileID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NULL,
    [IsDuplicate]                 BIT              NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_CandidateDuplicateProfile_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateDuplicateProfile] PRIMARY KEY CLUSTERED ([CandidateDuplicateProfileID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

