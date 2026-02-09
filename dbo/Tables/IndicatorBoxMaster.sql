CREATE TABLE [dbo].[IndicatorBoxMaster] (
    [IndicatorBoxMasterID]        INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [ViewScoreSection]            NVARCHAR (MAX)   NOT NULL,
    [ContactAccessibilitySection] NVARCHAR (MAX)   NOT NULL,
    [ScoreBreakdownSection]       NVARCHAR (MAX)   NOT NULL,
    [VideoSection]                NVARCHAR (MAX)   NOT NULL,
    [LearnMoreSection]            NVARCHAR (MAX)   NOT NULL,
    [Layout]                      NVARCHAR (MAX)   NULL,
    [InternalStyle]               NVARCHAR (MAX)   NULL,
    [InternalScript]              NVARCHAR (MAX)   NULL,
    [EnablePostToSourceAbled]     BIT              CONSTRAINT [DF_IndicatorBoxMaster_EnablePostToSourceAbled] DEFAULT ((1)) NOT NULL,
    [IsActive]                    BIT              CONSTRAINT [DF_IndicatorBoxMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [UpdatedDate]                 DATETIME         NULL,
    [UpdatedBy]                   INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IndicatorBoxMaster] PRIMARY KEY CLUSTERED ([IndicatorBoxMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

