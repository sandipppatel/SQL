CREATE TABLE [dbo].[SMSMasterTest] (
    [SMSID]              INT              IDENTITY (1, 1) NOT NULL,
    [SMSBody]            VARCHAR (250)    NOT NULL,
    [SMSNumber]          VARCHAR (15)     NOT NULL,
    [SMSDateTime]        DATETIME         NULL,
    [SMSStatus]          INT              NOT NULL,
    [IsSMSReceiveOrSend] BIT              NOT NULL,
    [SMSActualStatus]    INT              NULL,
    [CandidateID]        INT              NULL,
    [RequirementID]      INT              NULL,
    [UserID]             INT              NULL,
    [ActionID]           INT              NULL,
    [SMSUniqueID]        VARCHAR (100)    NULL,
    [SMSDeliveryStatus]  VARCHAR (20)     NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

