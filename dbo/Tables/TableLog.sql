CREATE TABLE [dbo].[TableLog] (
    [TableLogID] BIGINT           IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TableName]  VARCHAR (55)     NOT NULL,
    [DMLAction]  VARCHAR (25)     NULL,
    [RecordID]   BIGINT           NOT NULL,
    [UserID]     INT              NOT NULL,
    [ActionDate] DATETIME         NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_TableLog_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ExistingID] INT              NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TableLog] PRIMARY KEY CLUSTERED ([TableLogID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

