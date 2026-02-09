CREATE TABLE [dbo].[TalentShowCaseReasonMaster] (
    [TalentShowCaseReasonMasterID] INT           IDENTITY (1, 1) NOT NULL,
    [ReasonTypeID]                 INT           NOT NULL,
    [Reason]                       VARCHAR (500) NOT NULL,
    [CreatedDate]                  DATETIME      CONSTRAINT [DF__TalentSho__Creat__76A06636] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK__TalentSh__49C4586CB9AE00DB] PRIMARY KEY CLUSTERED ([TalentShowCaseReasonMasterID] ASC),
    CONSTRAINT [FK__TalentSho__Reaso__75AC41FD] FOREIGN KEY ([ReasonTypeID]) REFERENCES [dbo].[ReasonTypeMaster] ([ReasonTypeID])
);


GO

