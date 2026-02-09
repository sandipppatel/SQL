CREATE TABLE [dbo].[MergedCompanyLog] (
    [MergedCompanyLogID] INT              IDENTITY (1, 1) NOT NULL,
    [MergedCompanyID]    INT              NULL,
    [CompanyID]          INT              NULL,
    [ActionTakenDate]    DATETIME         DEFAULT (getdate()) NULL,
    [ActionTakenBy]      INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MergedCompanyLog] PRIMARY KEY CLUSTERED ([MergedCompanyLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

