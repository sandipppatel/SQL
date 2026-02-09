CREATE TABLE [dbo].[VeteranUserMilitaryServiceBillet] (
    [VeteranUserMilitaryServiceBilletID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceID]       INT              NOT NULL,
    [BilletName]                         VARCHAR (1000)   NULL,
    [StartLiving]                        VARCHAR (20)     NULL,
    [EndLiving]                          VARCHAR (20)     NULL,
    [OccupationSpecification]            VARCHAR (1000)   NULL,
    [Unit]                               VARCHAR (150)    NULL,
    [BilletRank]                         VARCHAR (1000)   NULL,
    [BilletGrade]                        VARCHAR (50)     NULL,
    [MOSorCurrentWorkDescribe]           VARCHAR (4000)   NULL,
    [BilletAccomplishment]               VARCHAR (150)    NULL,
    [AwardReceivedWhileBillet]           VARCHAR (150)    NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserMilitaryServiceBillet] PRIMARY KEY CLUSTERED ([VeteranUserMilitaryServiceBilletID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserMilitaryServiceBillet_VeteranUserMilitaryService] FOREIGN KEY ([VeteranUserMilitaryServiceID]) REFERENCES [dbo].[VeteranUserMilitaryService] ([VeteranUserMilitaryServiceID])
);


GO

