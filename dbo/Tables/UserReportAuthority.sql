CREATE TABLE [dbo].[UserReportAuthority] (
    [ReportAuthorityID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]            INT              NOT NULL,
    [ParentUserID]      INT              NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_UserReportAuthority_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserReportAuthority] PRIMARY KEY CLUSTERED ([ReportAuthorityID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserReportAuthority_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

