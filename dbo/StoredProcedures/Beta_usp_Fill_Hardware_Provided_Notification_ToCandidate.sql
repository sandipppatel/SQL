
CREATE PROCEDURE [dbo].[Beta_usp_Fill_Hardware_Provided_Notification_ToCandidate] 

/*
Author		: Haresh Kyada
Created On	: 07/23/2021
Description	: notify candidate to fill the item provided to candidate
*/
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 DECLARE @CompanyID TINYINT = 1
             DECLARE @EmailBody NVARCHAR(MAX)= NULL;
             DECLARE @FromEmailID INT= 320 --rangam cares
             DECLARE @UserID INT=55

             DECLARE @Subject VARCHAR(250)='Please fill checklist of the equipment received from the client';
             
			 DECLARE @SourceProsUrl VARCHAR(500)= NULL;             
             SELECT @SourceProsUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = @CompanyID
			 SELECT @EmailBody = ViewContent
                    FROM ViewMaster WITH (NOLOCK)
                    WHERE ViewPath = '/Views/MailTemplate/HardwareRequestNotification.cshtml'
                          AND CompanyID = @CompanyID;
			 
			
			DECLARE @Result TABLE(RowNum INT,CandidateID INT,FirstName VARCHAR(50),Email VARCHAR(255),OfferAcceptedID INT,ClientName VARCHAR(100))
             
			 INSERT INTO @Result(RowNum,CandidateID,FirstName,Email,OfferAcceptedID,ClientName)
			 SELECT	ROW_NUMBER() OVER(ORDER BY OAM.OfferAcceptedID DESC)RowNum
				,CC.CandidateID
				,CC.FirstName
				,CC.Email
				,OAM.OfferAcceptedID
				,client.ClientName
			  FROM  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN ClientMaster client WITH(NOLOCK)
					ON client.ClientID=RM.ClientID
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
					ON HSM.HiringStatusID=OAM.HiringStatusID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) 
					ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT JOIN Employment E WITH (NOLOCK) 
					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) 
					ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) 
					ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				LEFT OUTER JOIN (
					SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EmploymentEndDate,
						ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
						FROM EmploymentEnd)enddate 
					ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID and enddate.destrank = 1
				LEFT JOIN(
				SELECT Count(0) cnt,OfferAcceptedID FROM CandidateBelongItemTxn WITH(NOLOCK)
				GROUP BY OfferAcceptedID
				)ItemBelongs ON ItemBelongs.OfferAcceptedID=OAM.OfferAcceptedID
				WHERE  ss.CompanyID=@CompanyID
					AND  CAST(DATEADD(day,7,ISNULL(E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)=CAST(GETDATE() AS DATE)
					AND OAM.HiringStatusID = 2
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND ItemBelongs.OfferAcceptedID IS NULL
					
			
			DECLARE @Min INT=1,@Max INT=0
			SELECT @Max=COUNT(0) FROM @Result

			DECLARE @bodyMsg nvarchar(max)
			
			DECLARE @tableHTML nvarchar(max)
			DECLARE @Table NVARCHAR(MAX) = ''
			IF (SELECT COUNT(1) FROM @Result) > 0
				BEGIN
					SELECT @Table = @Table +'<tr style="background-color: #ffffff;">' +
						'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;"><a target="_blank" href="'+ @SourceProsUrl+'en-us/Front/Candidate/Details/'+LTRIM(RTRIM(STR(CandidateID)))+ '">'+ FirstName+ '</a></td>' +
						'</tr>'
					FROM @Result
			
					SET @tableHTML =
						N'<table border="1"align="center" cellpadding="2" cellspacing="0" style=”color:purple;font-family:arial,helvetica,sans-serif;text-align:center;" >' +
						N'<tr style ="font-size: 14px;font-weight: normal;background: #b9c9fe;">
						<th style="width: 95px;font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Conusltant Name</th>
						</tr>' + @Table +	N'</table>'
				
					SELECT @tableHTML as html
				END
			WHILE(@Min<=@Max)
				BEGIN
					IF(@EmailBody IS NOT NULL)
                        BEGIN
							DECLARE @CandidateID INT=0
							DECLARE @OfferAcceptedID INT=0
                            DECLARE @CandidateName VARCHAR(250)='';
							DECLARE @EmailTo VARCHAR(255)='';
							DECLARE @EmailText NVARCHAR(MAX)
							DECLARE @SiteUrlIn VARCHAR(500) = NULL 
							DECLARE @ClientName VARCHAR(1000)='client';							
							SELECT @CandidateID=CandidateID
								,@CandidateName=FirstName
								,@OfferAcceptedID=OfferAcceptedID							
								,@ClientName=ClientName
								,@EmailTo=Email
							FROM @Result WHERE RowNum=@Min
							
							DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL						
							
							SET @SiteUrlIn=@SourceProsUrl+'Acknowledge/HardwareRequest?key=';
							SET @qs='cID='+LTRIM(RTRIM(STR(@CandidateID)))
							SET @qs=@qs+'&oaID='+ LTRIM(RTRIM(STR(@OfferAcceptedID)))
							
							--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))	
							--SELECT @encoded=[dbo].[AESEncrypt](@qs)	
							SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))
							
							SET @SiteUrlIn=@SiteUrlIn+@encoded
														
                            SET @EmailText = @EmailBody;
                            
                            SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));
							SET @EmailText = REPLACE(@EmailText, '#pageLink#', ISNULL(@SiteUrlIn, '#'));
                            SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, 'client'));

							EXEC [dbo].[Beta_usp_IU_EmailToCandidate]
                                  @FromEmailID = @FromEmailID,
                                  @EmailTo = @EmailTo,
                                  @EmailSubject = @Subject,
                                  @EmailBody = @EmailText,
                                  @EmailSentTypeID = 1,
                                  @CandidateID = @CandidateID,
                                  @RequirementID = 0,
                                  @UserID = @UserID,
                                  @EmailReceiveFromSvcID = 0,
                                  @EmailStatusID = 0,
                                  @IsInstantMail = 0,
                                  @CompanyID = @CompanyID;
                         END;
					SET @Min=@Min+1
				END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

