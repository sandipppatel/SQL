CREATE TABLE [dbo].[testtable] (
    [testtableid] INT           IDENTITY (1, 1) NOT NULL,
    [testcid]     INT           NOT NULL,
    [testcemail]  VARCHAR (255) NOT NULL,
    [insertedon]  DATETIME      DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([testtableid] ASC)
);


GO

