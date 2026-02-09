CREATE TABLE [dbo].[SAToday] (
    [SATodayID]     INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]     VARCHAR (50)     NOT NULL,
    [LastName]      VARCHAR (50)     NULL,
    [Email]         VARCHAR (255)    NOT NULL,
    [Phone]         VARCHAR (15)     NULL,
    [ReceiveTShirt] BIT              CONSTRAINT [DF_SAToday_ReceiveTShirt] DEFAULT ((0)) NOT NULL,
    [Address]       VARCHAR (100)    NULL,
    [ZipCodeID]     INT              NOT NULL,
    [CreatedDate]   DATETIME         CONSTRAINT [DF_SAToday_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [IWouldLikeTo]  INT              NOT NULL,
    [ScheduleDate]  DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SAToday] PRIMARY KEY CLUSTERED ([SATodayID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

