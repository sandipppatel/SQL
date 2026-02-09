CREATE TABLE [dbo].[PaypalSubscriberDetail] (
    [PaypalSubscriberDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [Email]                    VARCHAR (255)    NOT NULL,
    [FirstName]                VARCHAR (50)     NOT NULL,
    [LastName]                 VARCHAR (50)     NOT NULL,
    [PayerID]                  VARCHAR (100)    NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PaypalSubscriberDetail] PRIMARY KEY CLUSTERED ([PaypalSubscriberDetailID] ASC) WITH (FILLFACTOR = 90)
);


GO

