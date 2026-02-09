CREATE TABLE [dbo].[Revert_Candidate_ZipCode] (
    [CandidateID]     INT              NULL,
    [ZipCode]         VARCHAR (20)     NULL,
    [IsUpdateZipcode] BIT              NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_Revert_Candidate_ZipCode_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

