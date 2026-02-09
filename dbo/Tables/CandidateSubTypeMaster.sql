CREATE TABLE [dbo].[CandidateSubTypeMaster] (
    [CandidateSubTypeMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateTypeId]          TINYINT          NOT NULL,
    [CandidateSubTypeText]     VARCHAR (100)    NOT NULL,
    [IsActive]                 BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]              DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [ModifiedDate]             DATETIME         NULL,
    [ModifiedBy]               INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSubTypeMasterID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateTypeId]) REFERENCES [dbo].[CandidateTypeMaster] ([CandidateTypeId]),
    FOREIGN KEY ([CandidateTypeId]) REFERENCES [dbo].[CandidateTypeMaster] ([CandidateTypeId])
);


GO

