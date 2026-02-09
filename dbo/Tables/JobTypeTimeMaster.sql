CREATE TABLE [dbo].[JobTypeTimeMaster] (
    [JobTypeTimeMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [JobTypeTimeText]     VARCHAR (100)    NOT NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([JobTypeTimeMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

