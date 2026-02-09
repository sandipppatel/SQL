CREATE TABLE [dbo].[SMSMaster] (
    [SMSID]              INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SMSBody]            VARCHAR (350)    NULL,
    [SMSNumber]          VARCHAR (15)     NOT NULL,
    [SMSDateTime]        DATETIME         NULL,
    [SMSStatus]          INT              NOT NULL,
    [IsSMSReceiveOrSend] BIT              CONSTRAINT [DF_SMSMaster_IsSMSReceiveOrSend] DEFAULT ((0)) NOT NULL,
    [SMSActualStatus]    INT              NULL,
    [CandidateID]        INT              NULL,
    [RequirementID]      INT              NULL,
    [UserID]             INT              NULL,
    [ActionID]           INT              NULL,
    [SMSUniqueID]        VARCHAR (100)    NULL,
    [SMSDeliveryStatus]  VARCHAR (20)     NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_SMSMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SMSMaster] PRIMARY KEY CLUSTERED ([SMSID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID_ompanyID]
    ON [dbo].[SMSMaster]([CandidateID] ASC, [CompanyID] ASC)
    INCLUDE([RequirementID], [UserID]);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateID]
    ON [dbo].[SMSMaster]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_CompanyID]
    ON [dbo].[SMSMaster]([CompanyID] ASC)
    INCLUDE([RequirementID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementID]
    ON [dbo].[SMSMaster]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_SMSStatus_IsSMSReceiveOrSend]
    ON [dbo].[SMSMaster]([SMSStatus] ASC, [IsSMSReceiveOrSend] ASC)
    INCLUDE([SMSID], [SMSBody], [SMSNumber], [SMSDateTime], [SMSActualStatus], [CandidateID], [RequirementID], [UserID], [ActionID], [SMSUniqueID], [SMSDeliveryStatus], [CompanyID]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_SMSUniqueID]
    ON [dbo].[SMSMaster]([SMSUniqueID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Receive, 1=Send', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'SMSMaster', @level2type = N'COLUMN', @level2name = N'IsSMSReceiveOrSend';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'0=Not Sent, 1=Sent, 2=Failed and relevant with Receive', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'SMSMaster', @level2type = N'COLUMN', @level2name = N'SMSStatus';


GO

