CREATE TABLE [dbo].[HiringBackgroundAndDrugCheck] (
    [BackgroundAndDrugCheckID]           INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferAcceptedID]                    INT              NOT NULL,
    [ApplicableSSN]                      VARCHAR (250)    NULL,
    [HiringBackgroundAndDrugCheckStatus] VARCHAR (250)    NOT NULL,
    [SendMailDate]                       DATETIME         NULL,
    [SendMailByUser]                     INT              NULL,
    [CompanyID]                          TINYINT          CONSTRAINT [DF_HiringBackgroundAndDrugCheck_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [BackgroundComment]                  VARCHAR (500)    NULL,
    [CreatedBy]                          INT              NULL,
    [CreatedDate]                        DATETIME         DEFAULT (getdate()) NULL,
    [ModifiedBy]                         INT              NULL,
    [ModifiedDate]                       DATETIME         NULL,
    [BackGroundClearanceDate]            DATETIME         NULL,
    [PlainApplicableSSN]                 VARCHAR (1000)   NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    [WorkBuddy]                          INT              NULL,
    [Mentor]                             INT              NULL,
    [PeerBuddy]                          INT              NULL,
    [NewApplicableSSN]                   VARCHAR (250)    NULL,
    CONSTRAINT [PK_HiringBackgroundAndDrugCheck] PRIMARY KEY CLUSTERED ([BackgroundAndDrugCheckID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiringBackgroundAndDrugCheck_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

CREATE NONCLUSTERED INDEX [IX_HiringBackgroundAndDrugCheck_OfferAcceptedID]
    ON [dbo].[HiringBackgroundAndDrugCheck]([OfferAcceptedID] ASC)
    INCLUDE([BackgroundAndDrugCheckID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

