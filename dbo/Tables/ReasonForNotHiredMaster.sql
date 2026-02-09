CREATE TABLE [dbo].[ReasonForNotHiredMaster] (
    [ReasonForNotHiredID]   INT              IDENTITY (1, 1) NOT NULL,
    [ReasonForNotHiredText] VARCHAR (200)    NULL,
    [CompanyID]             TINYINT          NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReasonForNotHired] PRIMARY KEY CLUSTERED ([ReasonForNotHiredID] ASC) WITH (FILLFACTOR = 90)
);


GO

