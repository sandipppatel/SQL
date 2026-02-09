CREATE TABLE [dbo].[WorkFieldMaster] (
    [WorkFieldID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [FieldName]   VARCHAR (250)    NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_WorkFieldMaster] PRIMARY KEY CLUSTERED ([WorkFieldID] ASC) WITH (FILLFACTOR = 90)
);


GO

