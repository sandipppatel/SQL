CREATE TYPE [dbo].[VeteranUserMilitaryServiceBilletType] AS TABLE (
    [VeteranUserMilitaryServiceBilletID] INT            NULL,
    [BilletName]                         VARCHAR (1000) NULL,
    [StartLiving]                        VARCHAR (20)   NULL,
    [EndLiving]                          VARCHAR (20)   NULL,
    [OccupationSpecification]            VARCHAR (1000) NULL,
    [Unit]                               VARCHAR (150)  NULL,
    [BilletRank]                         VARCHAR (1000) NULL,
    [BilletGrade]                        VARCHAR (50)   NULL,
    [MOSorCurrentWorkDescribe]           VARCHAR (4000) NULL,
    [BilletAccomplishment]               VARCHAR (150)  NULL,
    [AwardReceivedWhileBillet]           VARCHAR (150)  NULL);


GO

