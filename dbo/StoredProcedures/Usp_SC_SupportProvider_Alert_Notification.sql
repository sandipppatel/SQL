
CREATE PROCEDURE[Usp_SC_SupportProvider_Alert_Notification]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	07/20/2023
-- Description:	send email alert based on subscirbe score set 
-- Command:     EXEC Usp_SC_SupportProvider_Alert_Notification 51,12245
@JobAlertId Int = 0,
@UserId INT = 0
AS
	BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
			
				DECLARE @Min INT=1,@Max int=0
				DECLARE @Table VARCHAR(MAX)=''
			    --SELECT @Max=MAX(RowNum) FROM #tmpSchedule
				DECLARE @EmailTo VARCHAR(100) = null;
			    DECLARE @Body VARCHAR(MAX),@Subject VARCHAR(1024)		
			    SELECT @Body=Body,@Subject=Subject FROM TenantTemplateTxn WITH(NOLOCK) WHERE Title='Support Provider Alert Jobs'

                DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)
				DECLARE @RequirementFinal TABLE (RequirementID INT)

				DECLARE @JobListFinal TABLE (JobTitleText VARCHAR(100),
			                    JobTypeText VARCHAR(100),
				                RemoteOptionType  VARCHAR(100),
				                Duration VARCHAR(100),
				                RequirementID INT,			   
				                DepartmentName VARCHAR(100),
				                Location  VARCHAR(100))

				DECLARE @Keyword VARCHAR(100) =NULL;
				DECLARE @JobTypeID INT = 0;
				DECLARE @Cnt INT=0
				  Select  
				      @Keyword = Keyword ,
				  	  @JobTypeID = JobTypeID 
			      from SupportProviderJobAlert
			      where SupportProviderJobAlertID = @JobAlertId

				IF(@Keyword IS NOT NULL AND @Keyword<>'')
					BEGIN
						SET @Cnt=@Cnt+1
						INSERT INTO @RequirementSearch(ID,RequirementID)
						SELECT @Cnt,RM.RequirementID
						FROM RequirementMaster RM with (nolock)
						INNER JOIN JobTitleMaster JT with (nolock) 
							ON JT.JobTitleID = RM.JobTitleID
						WHERE JT.JobTitleText like '%'+@Keyword+'%'	
					END
			IF EXISTS(select 1 from SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					WHERE  RM.RemoteOptionTypeID IN ( select RemoteOptionTypeID FROM SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END
			IF EXISTS(select 1 from SupportProviderJobAlertCategoryTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					WHERE  RM.CategoryID IN ( select CategoryID FROM SupportProviderJobAlertCategoryTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END		
			IF EXISTS(select 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId AND CityID IS NOT NULL)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					INNER JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RL.RequirementID = rm.RequirementID
					INNER JOIN	AddressMaster AM WITH (NOLOCK) 
						ON RL.AddressID = AM.AddressID
					INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
						ON vw_add.AddressID=AM.AddressID
					WHERE  vw_add.CityID IN ( select CityID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END
			IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND StateID IS NOT NULL)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					INNER JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RL.RequirementID = rm.RequirementID
					INNER JOIN	AddressMaster AM WITH (NOLOCK) 
						ON RL.AddressID = AM.AddressID
					INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
						ON vw_add.AddressID=AM.AddressID
					WHERE  vw_add.StateID IN ( SELECT StateID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END
			IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND CountryID IS NOT NULL)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					INNER JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RL.RequirementID = rm.RequirementID
					INNER JOIN	AddressMaster AM WITH (NOLOCK) 
						ON RL.AddressID = AM.AddressID
					INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
						ON vw_add.AddressID=AM.AddressID
					WHERE  vw_add.CountryID IN ( SELECT CountryID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END
			IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND ZIPCode IS NOT NULL)
				BEGIN
					SET @Cnt=@Cnt+1
					INSERT INTO @RequirementSearch(ID,RequirementID)
					SELECT @Cnt,RM.RequirementID
					FROM RequirementMaster RM with (nolock)
					INNER JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RL.RequirementID = rm.RequirementID
					INNER JOIN	AddressMaster AM WITH (NOLOCK) 
						ON RL.AddressID = AM.AddressID
					INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
						ON vw_add.AddressID=AM.AddressID
					WHERE  vw_add.ZIPCodeID IN ( SELECT ZIPCode FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @JobAlertId)
				END
	  
	 
				 ;WITH ReqIDs  AS 
  			(
  				SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN, 
  				tt.RequirementID 
  				FROM @RequirementSearch tt
  			)					 
			      Insert into @RequirementFinal (RequirementID) 
			      SELECT ttt.RequirementID
  		          FROM ReqIDs  ttt 
		          --WHERE rn = @Cnt 

	          INSERT INTO @JobListFinal
			          (   
					      JobTitleText,
			              JobTypeText,
				          RemoteOptionType,
				          Duration,
				          RequirementID,			   
				          DepartmentName,
				          Location
					  )	 
		           select top 3
			            JT.JobTitleText
			           ,JTM.JobTypeText
				       ,OTM.DisplayCaption RemoteOptionType
				       ,Rm.RequirementDuration
				       ,Rm.RequirementID			   
				       ,DM.DepartmentName
				       ,vw_Add.BaseAddress as Location			   
				   from @RequirementFinal RF 
             inner join  RequirementMaster RM with (nolock)
			       on RF.RequirementID = RM.RequirementID
			 left join JobTitleMaster JT with (nolock) 
			       on JT.JobTitleID = RM.JobTitleID
			 left join JobTypeMaster JTM with (nolock) 
			       on JTM.JobTypeID = RM.JobTypeID
			 left join RemoteOptionTypeMaster OTM with (nolock) 
			       on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
			 left join DepartmentMaster DM with (nolock) 
			       on DM.DepartmentID = RM.DepartmentID
			 LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
			       ON CM.ClientID = RM.ClientID
			 LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			       ON RL.RequirementID = rm.RequirementID
			 LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
			       ON vw_add.AddressID=RL.AddressID
				   order by rm.CreatedDate 
		
				IF (@cnt>0)
					BEGIN		
					  SELECT @Table = @Table +'<tr><td></td>' +
					  '<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px;letter-spacing: 0.3px; color: #55627B; ">'+
					  '<img height="10" src="http://dev.sourceconnect.ai/mail-images/jai-icon.png" /> JAI</td>' +
					  '<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px;color: #55627B; ">'+
					  '<img height="10" src="http://dev.sourceconnect.ai/mail-images/lai-icon.png" /> LAI</td>' +
					  '<td style="font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px; color: #55627B; ">Qualified <br />Candidates</td>' +							
					  '</tr>'
			
		      	    	SELECT @Table = @Table +
		      	    		'<tr style="background: #F8F8F9; border-radius: 8px; margin: 8px; padding: 10px; font-family: ''Poppins''; font-style: normal; font-weight: 400; font-size: 14px; line-height: 24px; letter-spacing: 0.01em;">' +
		      	    		'<td style="padding:10px;font-weight: normal;vertical-align: middle;"><a href="http://dev.sourceconnect.ai/Job/ScannedJobs" style="font-family: Poppins; font-style: normal; font-weight: 600; font-size: 16px; line-height: 24px;letter-spacing: 0.01em; text-decoration-line: none; color: #0072DD;">'+ISNULL(JobTitleText,'')+'</a><br />'+ISNULL(Location,'')+'</td>'+
		      	    		'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+ISNULL(Duration,'')+','+ISNULL(JobTypeText,'')+'</td>'+
		      	    		'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+ISNULL(DepartmentName,'')+'</td>'+
		      	    		'</tr>'
		      	    	FROM @JobListFinal
			
								SELECT @Table =
									'<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="width: 100%; border-right: hidden; border-collapse: separate; border-spacing: 0 15px;"><tbody>'
									+ @Table +'<tr>'+
									'<td colspan="4" style="text-align:center;">'+
									'<a style="background: #9126A6; border-radius: 8px; color: #fff; padding: 9px; text-decoration: none;" href="http://dev.sourceconnect.ai/Job/ScannedJobs">More Jobs</a>'+
									'</td>'+
									'</tr>'+
									'</tbody>'+
									'</table>'

								DECLARE @BodyResult VARCHAR(MAX)=''
						
								SET @BodyResult=@Body

								SET @BodyResult=REPLACE(@BodyResult,'#RecordList#',@Table) 
								--SET @BodyResult=REPLACE(@BodyResult,'#MatchingJob#',LTRIM(RTRIM(STR(@TotalMatch)))) 
								--SET @BodyResult=REPLACE(@BodyResult,'#JAIScore#',@JAIScoreCondition) 
								--SET @BodyResult=REPLACE(@BodyResult,'#LAIScore#',@LAIScoreCondition) 
								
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
								--EXEC [dbo].[usp_IU_Replica_EmailToCandidate] @ID;
					END	
							
			  --DROP TABLE @JobListFinal
      END TRY
      BEGIN CATCH
           EXEC uspErrorHandling;
      END CATCH;
   END;

GO

