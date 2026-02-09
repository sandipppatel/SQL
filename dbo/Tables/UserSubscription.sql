CREATE TABLE [dbo].[UserSubscription] (
    [UserSubscriptionID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]          INT              NOT NULL,
    [MaxUser]            VARCHAR (100)    NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [NewMaxUser]         VARCHAR (100)    NULL,
    [PlainMaxUser]       VARCHAR (MAX)    NULL,
    CONSTRAINT [PK_UserSubscription] PRIMARY KEY CLUSTERED ([UserSubscriptionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserSubscription_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

