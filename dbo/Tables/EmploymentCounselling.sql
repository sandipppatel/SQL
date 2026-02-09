CREATE TABLE [dbo].[EmploymentCounselling] (
    [CounsellingID]     INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID] INT              NOT NULL,
    [StartDate]         DATETIME         NOT NULL,
    [EndDate]           DATETIME         NULL,
    [Rate]              NUMERIC (8, 2)   NULL,
    [Purpose]           VARCHAR (4000)   NULL,
    [IsComplete]        BIT              CONSTRAINT [DF_EmploymentCounselling_IsComplete] DEFAULT ((0)) NOT NULL,
    [HRComments]        VARCHAR (4000)   NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_EmploymentCounselling_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_EmploymentCounselling_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentCounselling] PRIMARY KEY CLUSTERED ([CounsellingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentCounselling_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

