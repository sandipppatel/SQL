CREATE TABLE [dbo].[CandidateSourceMaster] (
    [CandidateSourceMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [SourceText]              VARCHAR (100)    NOT NULL,
    [CreatedBy]               INT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [IsActive]                BIT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSourceMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

