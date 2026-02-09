CREATE TABLE [dbo].[IndicatorSendReport] (
    [IndicatorSendReportID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                  VARCHAR (100)    NOT NULL,
    [Email]                 VARCHAR (255)    NOT NULL,
    [Phone]                 VARCHAR (20)     NOT NULL,
    [IsRegister]            BIT              CONSTRAINT [DF_IndicatorSendReport_IsRegister] DEFAULT ((0)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckSendReport] PRIMARY KEY CLUSTERED ([IndicatorSendReportID] ASC) WITH (FILLFACTOR = 90)
);


GO

