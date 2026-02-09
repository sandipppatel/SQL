CREATE TABLE [dbo].[EmploymentSupervisorDetail] (
    [EmploymentSupervisorDtlID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]         INT              NOT NULL,
    [SupervisorName]            VARCHAR (100)    NULL,
    [SupervisorEmail]           VARCHAR (255)    NULL,
    [SupervisorWorkPhone]       VARCHAR (20)     NULL,
    [SupervisorFax]             VARCHAR (20)     NULL,
    [AddressID]                 INT              NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmploymentSupervisorDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentSupervisorDetail] PRIMARY KEY CLUSTERED ([EmploymentSupervisorDtlID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentSupervisorDetail_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_EmploymentSupervisorDetail_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

