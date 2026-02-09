CREATE TABLE [dbo].[IndustryTypeMaster] (
    [IndustryTypeID]   INT           IDENTITY (1, 1) NOT NULL,
    [IndustryTypeName] VARCHAR (100) NOT NULL,
    [IsActive]         BIT           CONSTRAINT [DF_IndustryTypeMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]        INT           NOT NULL,
    [CreatedDate]      DATETIME      NOT NULL,
    [ModifiedBy]       INT           NULL,
    [ModifiedDate]     DATETIME      NULL,
    [CompanyID]        TINYINT       NULL,
    CONSTRAINT [PK_IndustryTypeMaster] PRIMARY KEY CLUSTERED ([IndustryTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

