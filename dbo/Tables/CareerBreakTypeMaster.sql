CREATE TABLE [dbo].[CareerBreakTypeMaster] (
    [CareerBreakTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CareerBreakTypeText] VARCHAR (50)     NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [CompanyID]           INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CareerBreakTypeMaster] PRIMARY KEY CLUSTERED ([CareerBreakTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

