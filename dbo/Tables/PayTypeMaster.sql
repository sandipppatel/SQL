CREATE TABLE [dbo].[PayTypeMaster] (
    [PayTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [PayTypeText] VARCHAR (50)     NOT NULL,
    [CreatedDate] DATETIME         NOT NULL,
    [CompanyID]   INT              NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PayTypeMaster] PRIMARY KEY CLUSTERED ([PayTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

