CREATE TABLE [dbo].[CandidateRegistrationSourceMaster] (
    [CandidateRegistrationSourceMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [SourceName]                          VARCHAR (50)     NOT NULL,
    [IsActive]                            BIT              NOT NULL,
    [CreatedBy]                           INT              NOT NULL,
    [CreatedDate]                         DATETIME         NOT NULL,
    [ModifiedBy]                          INT              NULL,
    [ModifiedDate]                        DATETIME         NULL,
    [SortingOrder]                        INT              NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRegistrationSourceMaster] PRIMARY KEY CLUSTERED ([CandidateRegistrationSourceMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

