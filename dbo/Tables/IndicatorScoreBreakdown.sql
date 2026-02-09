CREATE TABLE [dbo].[IndicatorScoreBreakdown] (
    [IndicatorScoreBreakdownID] INT              IDENTITY (1, 1) NOT NULL,
    [MinScore]                  INT              NULL,
    [MaxScore]                  INT              NULL,
    [VideoLink]                 VARCHAR (250)    NULL,
    [Title]                     VARCHAR (150)    NULL,
    [ThumbnailLink]             VARCHAR (250)    NULL,
    [IndicatorTypeID]           INT              NULL,
    [ClientID]                  INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IndicatorScoreBreakdown] PRIMARY KEY CLUSTERED ([IndicatorScoreBreakdownID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_IndicatorScoreBreakdown_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_IndicatorScoreBreakdown_IndicatorTypeMaster] FOREIGN KEY ([IndicatorTypeID]) REFERENCES [dbo].[IndicatorTypeMaster] ([IndicatorTypeID])
);


GO

