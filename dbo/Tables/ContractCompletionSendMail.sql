CREATE TABLE [dbo].[ContractCompletionSendMail] (
    [MailSendID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID] INT              NOT NULL,
    [CandidateID]   INT              NOT NULL,
    [IsMailSend]    BIT              NOT NULL,
    [MailSendDate]  DATETIME         NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_ContractCompletionSendMail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContractCompletionSendMail] PRIMARY KEY CLUSTERED ([MailSendID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

