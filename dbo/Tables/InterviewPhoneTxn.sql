CREATE TABLE [dbo].[InterviewPhoneTxn] (
    [InterviewPhoneTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewID]         INT              NOT NULL,
    [PhoneNumber]         VARCHAR (15)     NOT NULL,
    [PhoneTypeID]         INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InterviewPhoneTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewPhoneTxn] PRIMARY KEY CLUSTERED ([InterviewPhoneTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewPhoneTxn_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewPhoneTxn_PhoneTypeMaster] FOREIGN KEY ([PhoneTypeID]) REFERENCES [dbo].[PhoneTypeMaster] ([PhoneTypeID])
);


GO

