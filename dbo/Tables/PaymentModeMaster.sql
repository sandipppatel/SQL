CREATE TABLE [dbo].[PaymentModeMaster] (
    [PaymentModeID]   INT              IDENTITY (1, 1) NOT NULL,
    [PaymentModeName] VARCHAR (50)     NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PaymentModeMaster] PRIMARY KEY CLUSTERED ([PaymentModeID] ASC) WITH (FILLFACTOR = 90)
);


GO

