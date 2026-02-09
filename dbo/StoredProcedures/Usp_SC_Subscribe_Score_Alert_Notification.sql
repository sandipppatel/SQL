
CREATE PROCEDURE[Usp_SC_Subscribe_Score_Alert_Notification]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	03/17/2022
-- Description:	send email alert based on subscirbe score set 
AS
	BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
			
			SELECT 
				RowNum=ROW_NUMBER()OVER(ORDER BY ss.SubscribeScoreID DESC)
				,SS.JobScrapingCompanyID
				,EmailTo
				,NoofJobs
				,JAIScore
				,LAIScore
				,CreatedBy
				,ClientID
				,S.ScheduleID
			INTO #tmpSchedule 
			FROM SubscribeScore SS WITH(NOLOCK)	
			INNER JOIN SubscribeScoreScheduleTxn SST WITH(NOLOCK)
				ON SST.SubscribeScoreID=SS.SubscribeScoreID
			left join Schedule S WITH(NOLOCK)
				ON S.ScheduleId=SST.ScheduleId			
			INNER JOIN ClientMaptoScrapingCompany CMSC WITH(NOLOCK) 
				ON CMSC.JobScrapingCompanyID=SS.JobScrapingCompanyID
		
			WHERE SST.ScheduleId in(						 
			SELECT	s.ScheduleId 
				FROM	Schedule s WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK) ON s.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Hourly'
					and GetDate() between DATEADD(Hour, s.StartHour, DATEADD(minute, s.StartMin, s.StartDate)) and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and (j.LastRunTime is null or DATEDIFF(minute, j.LastRunTime, GetDate()) >= (EveryHour*60) + EveryMinute)
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK) ON s.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Daily'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > s.RepeatDays)
					and (s.StartHour*60) + s.StartMin = (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())
	
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Weekly'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and DATEPART (weekday , GetDate()) = w.WeekDayId
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'WeeklySkip'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and DATEPART (weekday , GetDate()) = w.WeekDayId
					and DATEDIFF(week, j.LastRunTime, GetDate()) >= s.RepeatWeeks --j.LastRunTime
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) -- time
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day
	
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'WeekNumber'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and w.WeekDayId = DATEPART (weekday , GetDate())
					and m.MonthId = DATEPART (month , GetDate())
					and s.WeekOfMonth = (datepart(ww,GetDate())) + 1 - datepart(ww,dateadd(dd,-(datepart(dd,GetDate())-1),GetDate()))
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day
		
	
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleDay d  WITH(NOLOCK)ON d.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Monthly'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and DATEPART (month , GetDate()) = m.MonthId
					and (DATEPART (day , GetDate()) = d.DayId
						--or (d.DayId = 32 and DAY(DATEADD(d, -DAY(DATEADD(m,1,GetDate())),DATEADD(m,1,GetDate()))) = DATEPART(day ,GetDate()))
						)
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) -- run once a day
			
			UNION
	
			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Once'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
					and (j.LastRunTime is null) -- run once
			UNION

			SELECT	s.ScheduleId 
				FROM	Schedule s  WITH(NOLOCK)
					INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = j.ScheduleId
					INNER JOIN ScheduleDay d  WITH(NOLOCK)ON d.ScheduleId = j.ScheduleId
				WHERE	s.ScheduleType = 'Calendar'
					and GetDate() between s.StartDate and Coalesce(s.EndDate,CAST('12/12/2078' as DATE)) 
					and DATEPART (month , GetDate()) = m.MonthId
					and (DATEPART (day , GetDate()) = d.DayId)
					and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
					and (j.LastRunTime is null or DATEDIFF(Day, j.LastRunTime, GetDate()) > 0) 
		)

		
		DECLARE @Min INT=1,@Max int=0
		SELECT @Max=MAX(RowNum) FROM #tmpSchedule
		--set email template
		DECLARE @Body VARCHAR(MAX),@Subject VARCHAR(1024)
		
		SELECT @Body=Body,@Subject=[Subject] FROM TenantTemplateTxn WITH(NOLOCK) WHERE Title='Indicator Alert'
				
		WHILE(@Min<=@Max)
			BEGIN
				
				DECLARE @Table VARCHAR(MAX)=''
				DECLARE @NoofJobs INT,@CreatedBy INT=0
				DECLARE @EmailTo VARCHAR(MAX)=''
				DECLARE @JAIScoreCondition INT=0,@LAIScoreCondition INT=0,@ClientID INT=0,@ScheduleID INT=0

				--Set from Schedule table
				SELECT @NoofJobs=NoofJobs
					,@EmailTo=EmailTo
					,@CreatedBy=CreatedBy 
					,@JAIScoreCondition=JAIScore
					,@LAIScoreCondition=LAIScore
					,@ClientID=ClientID
					,@ScheduleID=ScheduleID
				FROM #tmpSchedule TC WHERE  TC.RowNum=@Min
				
				--Get The Current balance of job view for client
				DECLARE @TableRemaining as TABLE(TotalJob INT,RemainingJob INT,LastScoreDate DATETIME)

				INSERT INTO @TableRemaining(TotalJob,RemainingJob,LastScoreDate)
				EXEC USP_SC_Get_EmployerJobScanCount @ClientID
				
				--END of get balance

				--check the remaining balance is less than number of job in alert
				IF EXISTS(SELECT 1 FROM @TableRemaining)
					BEGIN
						DECLARE @RemainingJob INT 
						SELECT @RemainingJob=RemainingJob FROM @TableRemaining
						if(@RemainingJob>0)
							BEGIN
								IF(@RemainingJob<@NoofJobs) --if remaining job is less than number of job than set number of job as remaining jobs
									BEGIN
										SET @NoofJobs=@RemainingJob
									END
							END
						ELSE
							BEGIN
								SET @NoofJobs=0
							END
					
				
			
						SELECT JobTitle
							,Location
							,JCS.PAI
							,JCS.LAI 
							,ScannedViewJobID
							,CandidateCount=(SELECT Count(0) FROM resumematch RM WITH(NOLOCK) WHERE RM.RequirementID=JC.JobCollectionID )
							,JC.JobCollectionID
							,TotalMatchCount=Count(0) OVER() 
						INTO #Final FROM JobCollection JC WITH(NOLOCK)
						LEFT JOIN (SELECT JobcollectionID
								,MAX(ScannedViewJobID) ScannedViewJobID
								,ROW_NUMBER() OVER (PARTITION BY JobcollectionID ORDER BY JobcollectionID DESC )RowNumScn
							FROM ScannedViewJob SC WITH(NOLOCK) 
							GROUP BY JobcollectionID
							)ScnaJob ON ScnaJob.JobCollectionID=JC.JobCollectionID AND RowNumScn=1
						INNER JOIN #tmpSchedule TC 
							ON TC.JobScrapingCompanyID=JC.JobScrapingCompanyID AND TC.RowNum=@Min
						LEFT JOIN ScannedViewJob SC WITH(NOLOCK) 
							ON SC.JobCollectionID=JC.JobCollectionID
						WHERE JCS.PAI>=TC.JAIScore AND JCS.LAI>=TC.LAIScore
						ORDER BY JCS.PAI DESC,
							JCS.LAI DESC,
							JC.JobCollectionID
						OFFSET 0 ROWS FETCH NEXT @NoofJobs ROWS ONLY
								
						DECLARE @cnt int=0, @IndicatorURL VARCHAR(150) = ''
						SELECT @cnt=COUNT(0) FROM #Final
						SELECT @IndicatorURL = URLName FROM [dbo].[WebsiteURL] 
								WITH(NOLOCK) WHERE URLID = 11 
				
						IF (@cnt>0 AND LEN(@EmailTo)>0 AND @CreatedBy>0)
							BEGIN		

								SELECT @Table = @Table +'<tr><td></td>' +
								'<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px;letter-spacing: 0.3px; color: #55627B; ">'+
								'<img height="10" src="'+@IndicatorURL+'/mail-images/jai-icon.png" />JAI</td>' +
								'<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px;color: #55627B; ">'+
								'<img height="10" src="'+@IndicatorURL+'/mail-images/lai-icon.png" />LAI</td>' +
								'<td style="font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px; color: #55627B; ">Qualified <br />Candidates</td>' +							
								'</tr>'
			
				
								SELECT @Table = @Table +
									'<tr style="background: #F8F8F9; border-radius: 8px; margin: 8px; padding: 10px; font-family: ''Poppins''; font-style: normal; font-weight: 400; font-size: 14px; line-height: 24px; letter-spacing: 0.01em;">' +
									'<td style="padding:10px;font-weight: normal;vertical-align: middle;"><a href="'+@IndicatorURL+'/Job/ScannedJobs" style="font-family: Poppins; font-style: normal; font-weight: 600; font-size: 16px; line-height: 24px;letter-spacing: 0.01em; text-decoration-line: none; color: #0072DD;">'+ISNULL(JobTitle,'')+'</a><br />'+ISNULL(Location,'')+'</td>'+
									'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),convert(int,(PAI)))))+'</td>'+
									'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),convert(int,(LAI)))))+'</td>'+
									'<td style="text-align:center;padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),CandidateCount)))+'</td>
									</tr>'
								FROM #Final
			
								SELECT @Table =
									'<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="width: 100%; border-right: hidden; border-collapse: separate; border-spacing: 0 15px;"><tbody>'
									+ @Table +'<tr>'+
									'<td colspan="4" style="text-align:center;">'+
									'<a style="background: #9126A6; border-radius: 8px; color: #fff; padding: 9px; text-decoration: none;" href="'+@IndicatorURL+'/Job/ScannedJobs">More Jobs</a>'+
									'</td>'+
									'</tr>'+
									'</tbody>'+
									'</table>'

								DECLARE @BodyResult VARCHAR(MAX)=''
						
								SET @BodyResult=@Body
								
								--update the client click based on alert
								DECLARE @NoOfClientNotView INT=0
								SELECT @NoOfClientNotView=COUNT(0) FROM #Final WHERE ScannedViewJobID IS NULL

						
								UPDATE SubscriptionEmployerTxnHistory 
									SET UsedUniqueJob = UsedUniqueJob + @NoOfClientNotView		
									WHERE SubscriptionEmployerTxnID = 
									(
										SELECT  TOP 1  SEH.SubscriptionEmployerTxnID FROM 
										SubscriptionEmployerTxn SETxn WITH(NOLOCK)	
										INNER JOIN SubscriptionEmployerTxnHistory SEH WITH(NOLOCK)
											ON SEH.SubscriptionEmployerTxnID=SETxn.SubscriptionEmployerTxnID
										WHERE 
											SETxn.EmployerID = @ClientID
											AND CAST(GETUTCDATE() as date) BETWEEN CAST(SEH.StartDate as date) AND CAST(SEH.EndDate as date)
											AND SEH.SubscriptionStatusID=1
											ORDER BY SETxn.SubscriptionEmployerTxnID desc
									)
								
								

								--make an entry for not view jobs score
								INSERT INTO ScannedViewJob(JobcollectionID,IsActive,CreatedDate,CreatedBy,ModifyClick)
								SELECT JobCollectionID,1,GETDATE(),@CreatedBy,0 FROM #Final WHERE ScannedViewJobID IS NULL
								--end of count click
								
								DECLARE @TotalMatch INT
								SELECT @TotalMatch=MAX(TotalMatchCount) FROM #Final

								SET @BodyResult=REPLACE(@BodyResult,'#RecordList#',@Table) 
								SET @BodyResult=REPLACE(@BodyResult,'#MatchingJob#',LTRIM(RTRIM(STR(@TotalMatch)))) 
								SET @BodyResult=REPLACE(@BodyResult,'#JAIScore#',@JAIScoreCondition) 
								SET @BodyResult=REPLACE(@BodyResult,'#LAIScore#',@LAIScoreCondition) 
								
								SELECT '<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">'+
								'<html xmlns="http://www.w3.org/1999/xhtml">' +
								'<head>'+ @BodyResult +'</body></html>'
						
								DECLARE @ID INT= 0;
								INSERT INTO EmailToCandidate
									(FromEmailID,
									 EmailTo,
									 EmailSubject,
									 EmailBody,
									 EmailSentDate,
									 EmailSentTypeID,
									 RequirementID,
									 UserID,
									 CompanyID
									 ,UserTypeID
									)
								VALUES
									(1,
									@EmailTo,
									@Subject,
									@BodyResult,
									GETDATE(),
									1,
									NULL,
									1,
									1
									,4)
								SET @ID = IDENT_CURRENT('EmailToCandidate');
								EXEC [dbo].[usp_IU_Replica_EmailToCandidate] @ID;

								Update ScheduleJob SET LastRunTime=GetDate(),LastStatus=1 WHERE  ScheduleID=@ScheduleID
						
							END	
						ELSE
							BEGIN				
								Update ScheduleJob SET LastRunTime=GetDate(),LastStatus=1 WHERE  ScheduleID=@ScheduleID		
								print 'you are out of subscription click please upgrade your plan'
							END			
						DROP TABLE #Final
				END
				SET @Min=@Min+1
			END

		DROP TABLE #tmpSchedule
      END TRY
      BEGIN CATCH
           EXEC uspErrorHandling;
      END CATCH;
END;

GO

