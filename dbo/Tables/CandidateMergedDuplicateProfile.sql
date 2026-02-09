CREATE TABLE [dbo].[CandidateMergedDuplicateProfile] (
    [CandidateMergedDuplicateProfileID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]                       INT            NULL,
    [IsDuplicate]                       BIT            NULL,
    [IsMerged]                          BIT            NULL,
    [MergedToCandidateID]               INT            NULL,
    [MargedDate]                        DATETIME       NULL,
    [MargedBy]                          INT            NULL,
    [Note]                              VARCHAR (5000) NULL,
    CONSTRAINT [PK_CandidateMergedDuplicateProfile] PRIMARY KEY CLUSTERED ([CandidateMergedDuplicateProfileID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

