CREATE TABLE [dbo].[ClientRegistrationSourceTxn] (
    [ClientRegistrationSourceTxnID] INT      IDENTITY (1, 1) NOT NULL,
    [RegistrationSourceMasterID]    INT      NOT NULL,
    [ClientID]                      INT      NOT NULL,
    [IsActive]                      BIT      CONSTRAINT [DF__ClientReg__IsAct__087039A4] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                     INT      NOT NULL,
    [CreatedDate]                   DATETIME CONSTRAINT [DF__ClientReg__Creat__09645DDD] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]                     INT      NULL,
    [UpdatedDate]                   DATETIME NULL,
    CONSTRAINT [PK__ClientRe__4F5EEEFB277BC28E] PRIMARY KEY CLUSTERED ([ClientRegistrationSourceTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__ClientReg__Regis__0A5882163] FOREIGN KEY ([RegistrationSourceMasterID]) REFERENCES [dbo].[RegistrationSourceMaster] ([RegistrationSourceMasterID])
);


GO

