CREATE TABLE [dbo].[CallScriptMaster] (
    [CallScriptID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallScriptTitle]       VARCHAR (100)    NOT NULL,
    [CallScriptDescription] VARCHAR (500)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CallScriptMaster_COMPANYID] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CallScriptMaster] PRIMARY KEY CLUSTERED ([CallScriptID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

