CREATE TABLE [dbo].[EmploymentDetail] (
    [EmploymentDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]  INT              NOT NULL,
    [WorkEmail]          VARCHAR (255)    NULL,
    [WorkPhone]          VARCHAR (20)     NULL,
    [WorkFax]            VARCHAR (20)     NULL,
    [AddressID]          INT              NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_EmploymentDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentDetail] PRIMARY KEY CLUSTERED ([EmploymentDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_EmploymentDetail_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [fk_EmploymentDetail_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

