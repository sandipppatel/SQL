CREATE TABLE [dbo].[HiredCandidateCHKList] (
    [HiredCandidateCHKLID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [StartDate]            DATETIME         NULL,
    [EndDate]              DATETIME         NULL,
    [Comment]              VARCHAR (1000)   NULL,
    [IsLoginCreated]       BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsLoginCreated] DEFAULT ((0)) NOT NULL,
    [IsFieldGlass]         BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsFieldGlass] DEFAULT ((0)) NOT NULL,
    [IsChecked]            BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsChecked] DEFAULT ((0)) NOT NULL,
    [IsInsured]            BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsInsured] DEFAULT ((0)) NOT NULL,
    [IsEverified]          BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsEverified] DEFAULT ((0)) NOT NULL,
    [IsID]                 BIT              CONSTRAINT [DF_HiredCandidateCHKList_IsID] DEFAULT ((0)) NOT NULL,
    [EmailBoardingComment] VARCHAR (300)    NULL,
    [EmploymentOATXNID]    INT              NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_HiredCandidateCHKList_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [UserName]             VARCHAR (250)    NULL,
    [PassWord]             VARCHAR (50)     NULL,
    [PasswordHashEncoded]  NVARCHAR (2048)  NULL,
    [Salt]                 VARBINARY (32)   NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiredCandidateCHKList] PRIMARY KEY CLUSTERED ([HiredCandidateCHKLID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_HiredCandidateCHKList_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmploymentOATXNID]
    ON [dbo].[HiredCandidateCHKList]([EmploymentOATXNID] ASC)
    INCLUDE([StartDate], [EndDate], [Comment], [IsLoginCreated], [IsFieldGlass], [IsChecked], [IsInsured], [IsEverified], [IsID], [EmailBoardingComment], [UserName], [PassWord], [PasswordHashEncoded], [Salt]) WITH (FILLFACTOR = 85);


GO

