CREATE TABLE [dbo].[FaqMaster] (
    [FaqID]       INT              IDENTITY (1, 1) NOT NULL,
    [FaqQuestion] VARCHAR (500)    NOT NULL,
    [FaqAnswer]   VARCHAR (MAX)    NOT NULL,
    [CompanyID]   INT              NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FaqMaster] PRIMARY KEY CLUSTERED ([FaqID] ASC) WITH (FILLFACTOR = 90)
);


GO

