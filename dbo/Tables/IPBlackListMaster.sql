CREATE TABLE [dbo].[IPBlackListMaster] (
    [IpBlacklistID] INT              IDENTITY (1, 1) NOT NULL,
    [IPAddress]     VARCHAR (250)    NULL,
    [EmailAddress]  VARCHAR (500)    NULL,
    [CreateDate]    DATETIME         CONSTRAINT [DF_IPBlackListMaster_CreateDate] DEFAULT (getdate()) NULL,
    [IsDelete]      BIT              DEFAULT ((0)) NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IPBlackListMaster] PRIMARY KEY CLUSTERED ([IpBlacklistID] ASC) WITH (FILLFACTOR = 90)
);


GO

