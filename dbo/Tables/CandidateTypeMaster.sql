CREATE TABLE [dbo].[CandidateTypeMaster] (
    [CandidateTypeId]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [CandidateTypeText] VARCHAR (50)     NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_CandidateTypeMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]      DATETIME         CONSTRAINT [DF_CandidateTypeMaster_MidifiedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]         INT              NULL,
    [IsActive]          BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTypeMaster] PRIMARY KEY CLUSTERED ([CandidateTypeId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

