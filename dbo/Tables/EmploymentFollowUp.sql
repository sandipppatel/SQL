CREATE TABLE [dbo].[EmploymentFollowUp] (
    [EmploymentFollowUpID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]     INT              NOT NULL,
    [FollowUpComment]       VARCHAR (MAX)    NOT NULL,
    [FollowUpCommentBy]     INT              NOT NULL,
    [FollowUpCommentedDate] DATETIME         NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmploymentFollowUp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentFollowUp] PRIMARY KEY CLUSTERED ([EmploymentFollowUpID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentFollowUp_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_EmploymentFollowUp_UserMaster] FOREIGN KEY ([FollowUpCommentBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

