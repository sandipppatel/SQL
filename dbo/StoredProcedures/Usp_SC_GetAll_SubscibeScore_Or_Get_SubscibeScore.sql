
-- ==========================================================================================
-- Author:		Thorave Vishakha
-- Create date:	5/1/2022
-- Description:	To Get subscribe score 
-- EXEC [Usp_SC_GetAll_SubscibeScore_Or_Get_SubscibeScore] 9196
-- ==========================================================================================
CREATE PROCEDURE[Usp_SC_GetAll_SubscibeScore_Or_Get_SubscibeScore]
@UserId INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         -- Insert statements for procedure here
         BEGIN TRY
            SELECT ss.SubscribeScoreID,  
					EmailTo = SS.EmailTo,
                    SS.JobScrapingCompanyID,
                    JAIScore,
                    LAIScore,
                    NoJobs = NoofJobs,
                    [Time],
                    SS.IsActive,
                   -- CreatedBy,
                  --  CreatedDate,
                  --  ModifiedBy,
                  --  ModifiedDate,                 
                    SS.TimeZone,
					--Cast(RIGHT('0' + CAST(SS.Hours AS VARCHAR(2)), 2) AS Int)Hours,
                    SS.Hours,
					--Cast(RIGHT('0' + CAST(SS.Minutes AS VARCHAR(2)), 2) AS Int) Minutes,
                    SS.Minutes,					 
                    SS.Meridiem  ,
					Sc.ScheduleType Frequency ,
					Sc.ScheduleId,				
					CASE  
                      WHEN Sc.ScheduleType ='Weekly'THEN (select Top 1 WeekDayId from ScheduleWeek where ScheduleId=Sch.ScheduleId ) 
				       WHEN Sc.ScheduleType ='Monthly'THEN (select Top 1 DayId from ScheduleDay  where ScheduleId=Sch.ScheduleId  ) 
                    ELSE null 
                     END
					     as DeliveryDay
                    --,TotalCount = COUNT(0) OVER()
             FROM SubscribeScore SS WITH (NOLOCK) 
			 inner join SubscribeScoreScheduleTxn Sch on SS.SubscribeScoreID = Sch.SubscribeScoreID
			 inner join Schedule Sc on Sc.ScheduleId = Sch.ScheduleId
			 where ((@UserID = 0
                        AND 1 = 1)
                       OR (@UserID <> 0
                           AND SS.CreatedBy = @UserID)) 
     END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

