CREATE TABLE [dbo].[UserTokenTxn] (
    [UserTokenID] INT              IDENTITY (1, 1) NOT NULL,
    [UserId]      INT              NOT NULL,
    [TokenID]     VARCHAR (500)    NULL,
    [IsActive]    BIT              CONSTRAINT [DF_UserTokenTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate] DATETIME         CONSTRAINT [DF_UserTokenTxn_CreatedDate_1] DEFAULT (getdate()) NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_UserTokenTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserTokenTxn] PRIMARY KEY CLUSTERED ([UserTokenID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserTokenTxn_UserMaster_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

