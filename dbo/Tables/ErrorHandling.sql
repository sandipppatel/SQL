CREATE TABLE [dbo].[ErrorHandling] (
    [ID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Er_Number]    INT              NOT NULL,
    [Er_Message]   VARCHAR (4000)   NULL,
    [Er_Severity]  SMALLINT         NOT NULL,
    [Er_State]     SMALLINT         DEFAULT ((1)) NOT NULL,
    [Er_Procedure] VARCHAR (200)    NOT NULL,
    [Er_Line]      INT              DEFAULT ((0)) NOT NULL,
    [UName]        VARCHAR (128)    NULL,
    [HName]        VARCHAR (128)    NULL,
    [Time_Stamp]   DATETIME         NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

