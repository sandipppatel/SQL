CREATE TABLE [dbo].[ReasonForStagesMaster] (
    [ReasonID]   INT              IDENTITY (1, 1) NOT NULL,
    [ReasonText] VARCHAR (250)    NOT NULL,
    [ActionID]   INT              NULL,
    [CompanyID]  TINYINT          NOT NULL,
    [IsActive]   BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReasonForStagesMaster] PRIMARY KEY CLUSTERED ([ReasonID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ReasonForStagesMaster_ReasonForStagesMaster] FOREIGN KEY ([ReasonID]) REFERENCES [dbo].[ReasonForStagesMaster] ([ReasonID])
);


GO

