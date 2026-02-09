CREATE TABLE [dbo].[VisaMaster] (
    [VisaID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VisaName]        VARCHAR (100)    NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_VisaMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CountryID]       INT              NULL,
    [CreatedBy]       INT              DEFAULT ((55)) NULL,
    [CreatedDate]     DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         CONSTRAINT [DF__VisaMaste__Modif__0BD311EB] DEFAULT (getdate()) NULL,
    [IsActive]        BIT              CONSTRAINT [DF__VisaMaste__IsAct__0CC73624] DEFAULT ((1)) NULL,
    [VisaDiscription] NVARCHAR (1000)  NULL,
    CONSTRAINT [PK_VisaMaster] PRIMARY KEY CLUSTERED ([VisaID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

