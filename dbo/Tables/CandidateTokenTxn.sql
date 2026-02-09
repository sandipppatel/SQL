CREATE TABLE [dbo].[CandidateTokenTxn] (
    [CandidateTokenTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [DeviceTokenID]       VARCHAR (500)    NULL,
    [AppVersion]          VARCHAR (10)     NULL,
    [LoginDate]           DATETIME         NULL,
    [OSPlateform]         VARCHAR (20)     NULL,
    [OSVersion]           VARCHAR (10)     NULL,
    [CandidateID]         INT              NULL,
    [DeviceName]          VARCHAR (250)    NULL,
    [LastUpdateDate]      DATETIME         NULL,
    [IsActive]            BIT              CONSTRAINT [DF_UserLogHistory_IsActive] DEFAULT ((1)) NULL,
    [UniqueDeviceID]      VARCHAR (100)    NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_CandidateTokenTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [UserType]            INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [AppName]             VARCHAR (100)    DEFAULT ('RTN') NULL,
    CONSTRAINT [PK_CandidateLogHistory] PRIMARY KEY CLUSTERED ([CandidateTokenTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateTokenTxn_IsActive]
    ON [dbo].[CandidateTokenTxn]([IsActive] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateTokenTxn_CandidateID]
    ON [dbo].[CandidateTokenTxn]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

