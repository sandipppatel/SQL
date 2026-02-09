CREATE TABLE [dbo].[MenuActionMaster] (
    [MenuActionID]   INT              IDENTITY (1, 1) NOT NULL,
    [MenuActionName] VARCHAR (100)    NOT NULL,
    [CompanyID]      TINYINT          NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MenuActionMaster] PRIMARY KEY CLUSTERED ([MenuActionID] ASC) WITH (FILLFACTOR = 90)
);


GO

