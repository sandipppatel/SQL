CREATE TABLE [dbo].[IpBlockedRequestDataTxn] (
    [IpBlockedRequestDataTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CallMethod]                NVARCHAR (500)   NOT NULL,
    [RequestData]               NVARCHAR (MAX)   NOT NULL,
    [BrowserData]               NVARCHAR (MAX)   NOT NULL,
    [Email]                     NVARCHAR (128)   NULL,
    [IpAddress]                 NVARCHAR (50)    NOT NULL,
    [XSSProtectionTypeId]       INT              NOT NULL,
    [XSSProtectionDetails]      NVARCHAR (MAX)   NULL,
    [Notes]                     NVARCHAR (MAX)   NULL,
    [BlockedDateTime]           DATETIME         NOT NULL,
    [TenantMasterId]            INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IpBlockedRequestTxn] PRIMARY KEY CLUSTERED ([IpBlockedRequestDataTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO

