CREATE TABLE [dbo].[ReasonTypeMaster] (
    [ReasonTypeID]   INT           IDENTITY (1, 1) NOT NULL,
    [ReasonTypeText] VARCHAR (500) NULL,
    [CreatedDate]    DATETIME      CONSTRAINT [DF__ReasonTyp__Creat__60271532] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__ReasonTy__B87FDA26A2EF0330] PRIMARY KEY CLUSTERED ([ReasonTypeID] ASC)
);


GO

