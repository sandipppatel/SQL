CREATE TABLE [dbo].[IndicatorScoreTxn] (
    [IndicatorScoreTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [IndicatorScoreOutputID] INT              NOT NULL,
    [IndicatorSendReportID]  INT              NOT NULL,
    [SendReportDate]         DATETIME         NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckScoreTxn] PRIMARY KEY CLUSTERED ([IndicatorScoreTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_IndicatorScoreTxn_IndicatorScoreOutput] FOREIGN KEY ([IndicatorScoreOutputID]) REFERENCES [dbo].[IndicatorScoreOutput] ([IndicatorScoreOutputID]),
    CONSTRAINT [FK_IndicatorScoreTxn_IndicatorSendReport] FOREIGN KEY ([IndicatorSendReportID]) REFERENCES [dbo].[IndicatorSendReport] ([IndicatorSendReportID])
);


GO

