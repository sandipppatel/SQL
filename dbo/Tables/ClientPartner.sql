CREATE TABLE [dbo].[ClientPartner] (
    [ClientPartnerID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]            INT              NOT NULL,
    [FirstName]           VARCHAR (100)    NULL,
    [LastName]            VARCHAR (50)     NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [PhoneNumber]         VARCHAR (12)     NULL,
    [IsActive]            BIT              CONSTRAINT [df_ClientPartner_IsActive] DEFAULT ((1)) NOT NULL,
    [IsVMSIncluded]       BIT              CONSTRAINT [df_ClientPartner_IsVMSIncluded] DEFAULT ((0)) NOT NULL,
    [IsHiringMgrIncluded] BIT              CONSTRAINT [df_ClientPartner_IsHiringMgrIncluded] DEFAULT ((0)) NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [ServiceFee]          NUMERIC (9, 2)   NULL,
    [ServiceFeeType]      TINYINT          NULL,
    [OrganizationName]    VARCHAR (100)    NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ClientPartner_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientPartner] PRIMARY KEY CLUSTERED ([ClientPartnerID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientPartner_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientPartner_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N' 1 = amount, 2 = Percentage. If column has 0 values then ServiceFee not consider.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ClientPartner', @level2type = N'COLUMN', @level2name = N'ServiceFeeType';


GO

