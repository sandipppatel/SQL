CREATE TABLE [dbo].[ClientMarkupMaster] (
    [MarkupID]          INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]          INT              NULL,
    [MarkupTypeID]      INT              NULL,
    [ConditionID]       INT              NULL,
    [BillRateMin]       DECIMAL (18, 2)  NULL,
    [BillRateMax]       DECIMAL (18, 2)  NULL,
    [MarkupAppliedOnID] INT              NULL,
    [StartDate]         DATETIME         NULL,
    [EndDate]           DATETIME         NULL,
    [MarkupAmount]      DECIMAL (18, 2)  NULL,
    [IsActive]          BIT              NULL,
    [CreatedDate]       DATETIME         NULL,
    [CreatedBy]         INT              NULL,
    [CompanyID]         TINYINT          NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientMarkupMaster] PRIMARY KEY CLUSTERED ([MarkupID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientMarkupMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

