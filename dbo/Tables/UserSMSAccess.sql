CREATE TABLE [dbo].[UserSMSAccess] (
    [UserSMSAccessID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]          INT              NOT NULL,
    [IsAccess]        BIT              CONSTRAINT [DF_UserSMSAccess_IsAccess] DEFAULT ((0)) NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_UserSMSAccess_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserSMSAccess] PRIMARY KEY CLUSTERED ([UserSMSAccessID] ASC) WITH (FILLFACTOR = 90)
);


GO

