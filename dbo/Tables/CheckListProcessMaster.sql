CREATE TABLE [dbo].[CheckListProcessMaster] (
    [ProcessID]       INT              IDENTITY (1, 1) NOT NULL,
    [ProcessName]     VARCHAR (200)    NOT NULL,
    [CompanyID]       TINYINT          NOT NULL,
    [DisplayOrder]    INT              NULL,
    [ProcessViewFile] VARCHAR (MAX)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckListProcessMaster] PRIMARY KEY CLUSTERED ([ProcessID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

