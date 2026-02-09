CREATE TABLE [dbo].[PriorityCategoryMaster] (
    [PriorityCategoryID]   INT              IDENTITY (1, 1) NOT NULL,
    [PriorityCategoryName] VARCHAR (50)     NOT NULL,
    [CompanyID]            TINYINT          NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PriorityCategoryMaster] PRIMARY KEY CLUSTERED ([PriorityCategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

