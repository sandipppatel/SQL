CREATE TABLE [dbo].[IndicatorTypeMaster] (
    [IndicatorTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [IndicatorTypeText] VARCHAR (5)      NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IndicatorTypeMaster] PRIMARY KEY CLUSTERED ([IndicatorTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

