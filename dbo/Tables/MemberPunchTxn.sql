CREATE TABLE [dbo].[MemberPunchTxn] (
    [MemberPunchTxnID]     INT           IDENTITY (1, 1) NOT NULL,
    [TimecardID]           INT           NOT NULL,
    [PunchTypeID]          INT           NOT NULL,
    [PunchDateTime]        DATETIME      NOT NULL,
    [PunchSourceName]      VARCHAR (20)  NOT NULL,
    [TimeZoneID]           INT           NOT NULL,
    [PunchedByRangameCare] INT           NULL,
    [Notes]                VARCHAR (200) NULL,
    PRIMARY KEY CLUSTERED ([MemberPunchTxnID] ASC) WITH (FILLFACTOR = 85),
    FOREIGN KEY ([PunchTypeID]) REFERENCES [dbo].[PunchTypeMaster] ([PunchTypeID]),
    FOREIGN KEY ([TimeZoneID]) REFERENCES [dbo].[Timezone] ([Id])
);


GO

