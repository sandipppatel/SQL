CREATE TABLE [dbo].[VendorCallConversationTxn] (
    [VendorCallConversationTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CallConversationID]          INT              NOT NULL,
    [VendorID]                    INT              NOT NULL,
    [RequirementID]               INT              NULL,
    [UserID]                      INT              NOT NULL,
    [VendorCallConversationDate]  DATETIME         NOT NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_VendorCallConversationTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [OtherPhoneNumber]            VARCHAR (15)     NULL,
    CONSTRAINT [PK_VendorCallConversationTxn] PRIMARY KEY CLUSTERED ([VendorCallConversationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorCallConversationTxn_CallConversation] FOREIGN KEY ([CallConversationID]) REFERENCES [dbo].[CallConversation] ([CallConversationID]),
    CONSTRAINT [FK_VendorCallConversationTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_VendorCallConversationTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_VendorCallConversationTxn_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO

