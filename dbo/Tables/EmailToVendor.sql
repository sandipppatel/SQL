CREATE TABLE [dbo].[EmailToVendor] (
    [EmailToVendorID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FromEmailID]               INT              NOT NULL,
    [EmailTo]                   VARCHAR (MAX)    NOT NULL,
    [EmailSubject]              VARCHAR (MAX)    NULL,
    [EmailBody]                 VARCHAR (MAX)    NULL,
    [EmailSentDate]             DATETIME         CONSTRAINT [DF__EmailToVe__Email__611C5D5B] DEFAULT (getdate()) NOT NULL,
    [RequirementID]             INT              NULL,
    [UserID]                    INT              NOT NULL,
    [EmailStatusID]             INT              NOT NULL,
    [IsMailSendToSubcontractor] BIT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmailToVendor_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EmailToVendor__5F3414E9] PRIMARY KEY CLUSTERED ([EmailToVendorID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailToVe__Email__64ECEE3F] FOREIGN KEY ([EmailStatusID]) REFERENCES [dbo].[EmailStatusMaster] ([EmailStatusID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK__EmailToVe__FromE__60283922] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID]),
    CONSTRAINT [FK__EmailToVe__Requi__6304A5CD] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK__EmailToVe__UserI__63F8CA06] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE FULLTEXT INDEX ON [dbo].[EmailToVendor]
    ([EmailTo] LANGUAGE 1033, [EmailSubject] LANGUAGE 1033, [EmailBody] LANGUAGE 1033)
    KEY INDEX [PK__EmailToVendor__5F3414E9]
    ON [EmailToVendor];


GO

