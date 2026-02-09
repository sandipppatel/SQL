CREATE PROCEDURE [BETA_USP_IncentiveConfigAutoRun]

/*
    CREATED BY : SANDIP PATEL & HARESH KYADA
    CREATED DATE : 29/10/2020
    DESCRIPTION :  Insert Previous Quarter Incentive Records for current Quarter 
*/

AS
     BEGIN
         BEGIN TRY
             DECLARE @Dt DATETIME= GETDATE();
             IF DATEPART(Q, @Dt) = 1
                 BEGIN
                     --SELECT YEAR(@Dt),
                     --       DATEPART(Q, @Dt) - 1,
                     --       'A';
                     INSERT INTO [dbo].[IncentiveConfigMaster]
                     (RoleID,
                      Years,
                      Quarters,
                      QuarterStartDate,
                      QuarterEndDate,
                      MarginMin,
                      MarginMax,
                      ProposedAmount,
                      IncentiveTypeID,
                      ConditionID,
                      CompanyID,
                      CreatedBy,
                      CreatedDate,
                      ModifiedBy,
                      ModifiedDate
                     )
                            SELECT RoleID,
                                   YEAR(@Dt) Years,
                                   DATEPART(Q, @Dt) AS Quarters,
                                   DATEADD(QUARTER, +1, QuarterStartDate) QuarterStartDate,
                                   DATEADD(QUARTER, +1, QuarterEndDate) QuarterEndDate,
                                   MarginMin,
                                   MarginMax,
                                   ProposedAmount,
                                   IncentiveTypeID,
                                   ConditionID,
                                   1, -- CompanyID
                                   1081, -- CreatedBy
                                   @Dt,
                                   1081,
                                   @Dt
                            FROM [dbo].[IncentiveConfigMaster] WITH (NOLOCK)
                            WHERE 4 = DATEPART(Q, QuarterStartDate)
                                  AND YEAR(@Dt) - 1 = [Years]
						    AND NOT EXISTS(Select 1 from [dbo].[IncentiveConfigMaster] WITH (NOLOCK)
								WHERE DATEPART(Q, QuarterStartDate) = 1 AND YEAR(@Dt) = [Years] );
                 END;
             ELSE
                 BEGIN
                     --SELECT YEAR(@Dt),
                     --       DATEPART(Q, @Dt),
                     --       'B';
                     INSERT INTO [dbo].[IncentiveConfigMaster]
                     (RoleID,
                      Years,
                      Quarters,
                      QuarterStartDate,
                      QuarterEndDate,
                      MarginMin,
                      MarginMax,
                      ProposedAmount,
                      IncentiveTypeID,
                      ConditionID,
                      CompanyID,
                      CreatedBy,
                      CreatedDate,
                      ModifiedBy,
                      ModifiedDate
                     )
                            SELECT RoleID,
                                   YEAR(@Dt) Years,
                                   Quarters + 1 Quarters,
                                   DATEADD(QUARTER, +1, QuarterStartDate) QuarterStartDate,
                                   DATEADD(QUARTER, +1, QuarterEndDate) QuarterEndDate,
                                   MarginMin,
                                   MarginMax,
                                   ProposedAmount,
                                   IncentiveTypeID,
                                   ConditionID,
                                   1,
                                   1081,
                                   @Dt,
                                   1081,
                                   @Dt
                            FROM [dbo].[IncentiveConfigMaster] WITH (NOLOCK)
                            WHERE DATEPART(Q, @Dt) - 1 = DATEPART(Q, QuarterStartDate)
                                  AND YEAR(@Dt) = [Years]
						    AND NOT EXISTS(Select 1 from [dbo].[IncentiveConfigMaster] WITH (NOLOCK)
								WHERE DATEPART(Q, QuarterStartDate) = DATEPART(Q, @Dt) AND YEAR(@Dt) = [Years] );
                 END;
         END TRY
         BEGIN CATCH
             EXEC [dbo].[uspErrorHandling];
         END CATCH;
     END

GO

