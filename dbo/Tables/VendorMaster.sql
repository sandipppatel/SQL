CREATE TABLE [dbo].[VendorMaster] (
    [VendorID]         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VendorName]       VARCHAR (100)    NULL,
    [OrganizationName] VARCHAR (250)    NOT NULL,
    [Email]            VARCHAR (255)    NULL,
    [IsSubContractor]  BIT              CONSTRAINT [DF__VendorMas__IsSub__727BF387] DEFAULT ((0)) NOT NULL,
    [IsActive]         BIT              CONSTRAINT [DF__VendorMas__IsAct__737017C0] DEFAULT ((1)) NOT NULL,
    [VendorTypeID]     INT              NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_VendorMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsBlackListed]    BIT              CONSTRAINT [DF__VendorMas__IsBla__4F537E32] DEFAULT ((0)) NOT NULL,
    [Mobile]           VARCHAR (20)     NULL,
    [Office]           VARCHAR (20)     NULL,
    [Fax]              VARCHAR (20)     NULL,
    [IsSubscribed]     BIT              CONSTRAINT [DF_VendorMaster_Issubscribe] DEFAULT ((0)) NOT NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [CountryID]        INT              NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [LinkedInURL]      VARCHAR (500)    NULL,
    CONSTRAINT [PK__VendorMaster__7187CF4E] PRIMARY KEY CLUSTERED ([VendorID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorMaster_VendorTypeMaster] FOREIGN KEY ([VendorTypeID]) REFERENCES [dbo].[VendorTypeMaster] ([VendorTypeID])
);


GO

