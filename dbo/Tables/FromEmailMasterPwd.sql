CREATE TABLE [dbo].[FromEmailMasterPwd] (
    [srno]   BIGINT           NULL,
    [ID]     INT              IDENTITY (1, 1) NOT NULL,
    [EVal]   VARCHAR (255)    NULL,
    [decs]   NVARCHAR (MAX)   NULL,
    [LinkID] UNIQUEIDENTIFIER NULL
);


GO

