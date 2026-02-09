CREATE TABLE [dbo].[SupportProviderJobAlert] (
    [SupportProviderJobAlertID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                    INT              NULL,
    [AlertName]                 VARCHAR (250)    NOT NULL,
    [Email]                     VARCHAR (255)    NOT NULL,
    [Keyword]                   VARCHAR (1000)   NULL,
    [CompanyID]                 INT              NULL,
    [JobTypeID]                 INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderJobAlert] PRIMARY KEY CLUSTERED ([SupportProviderJobAlertID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID]),
    CONSTRAINT [FK__SupportPr__JobTy__3160C264] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID]),
    CONSTRAINT [FK_SupportProviderJobAlert_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

