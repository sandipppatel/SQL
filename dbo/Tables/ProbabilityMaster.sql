CREATE TABLE [dbo].[ProbabilityMaster] (
    [ProbabilityID] INT              IDENTITY (1, 1) NOT NULL,
    [Probability]   VARCHAR (250)    NULL,
    [Description]   VARCHAR (2000)   NULL,
    [CompanyID]     TINYINT          NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProbabilityMaster] PRIMARY KEY CLUSTERED ([ProbabilityID] ASC) WITH (FILLFACTOR = 90)
);


GO

