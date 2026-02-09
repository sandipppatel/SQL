




CREATE PROCEDURE [Usp_SC_IU_RequirementProcessTxn]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 02/16/2022
-- Description	: Insert or update Requirement process txn for Sourceabled Datababse into jobcollection
/*
	Parameters	: Exec [Usp_SC_IU_RequirementProcessTxn] 
*/
-- =============================================
	@RequirementID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		declare @Qualification varchar(50)=NULL
		declare @Experience    int=null
		declare @JobType		varchar(50)=null
		DECLARE @CallFrom bit=1
		IF NOT EXISTS (SELECT 1 FROM RequirementProcessTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID)
			BEGIN
				DECLARE @ID INT
					,@ClientID INT=0		
					,@ClientName     VARCHAR(250) = ''
					,@JobTitle       VARCHAR(200) = ''
					,@JobDescription VARCHAR(MAX) = ''
					,@Location       VARCHAR(200) = ''
					,@ZipCode       VARCHAR(200) = ''
					,@MappingClientID INT=0
					,@UserID INT=0
				SELECT @ClientID=rm.ClientID
					,@JobDescription=dbo.usp_ClearHTMLTags(RequirementJobDescription)
					,@ZipCode=am.ZIPCode
					,@Location=AM.MainAddress
					,@JobTitle=JTM.JobTitleText
					,@MappingClientID=CTA.MappingClientID
					,@UserID=RM.CreatedBy
				FROM RequirementMaster rm WITH (NOLOCK)
				INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
				INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
				LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
				LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
				INNER JOIN ClientAtsTxn CTA WITH(NOLOCK) ON CTA.ClientID=RM.ClientID
				LEFT JOIN RequirementProcessTxn RPT WITH(NOLOCK) ON RPT.RequirementID=RM.RequirementID
				WHERE rm.RequirementID = @RequirementID 
					AND RPT.RequirementID IS NULL

				SELECT @ClientName=ClientName From TalentArbor.dbo.ClientMaster WITH(NOLOCK) WHERE ClientID=@MappingClientID
				IF(@MappingClientID>0)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM TalentArbor.dbo.[JobPostTxn] WITH(NOLOCK) WHERE RequirementID=@RequirementID AND TalentChannelID=3)
							BEGIN
								DECLARE @TblJobCollection AS TABLE(JobCollectionID INT)		
								INSERT INTO @TblJobCollection EXEC TalentArbor.dbo.[Usp_SC_I_UploadJob] 
								@MappingClientID,@ClientName,@JobTitle,@JobDescription,@Location,@ZipCode,
								@Qualification 
								,@Experience    
								,@JobType		
								,@Source='Contingent'
								,@CallFrom=@CallFrom
								INSERT INTO RequirementProcessTxn(RequirementID,JobCollectionID,IsProcess,CreatedBy,CreatedDate)
								SELECT @RequirementID,JobCollectionID,1,
									CASE WHEN @UserID = 0 OR @UserID is null THEN 
										 (Select CreatedBy FROM RequirementMaster rm WITH (NOLOCK) WHERE rm.RequirementID = @RequirementID  )
										ELSE @UserID
									END
										,GETDATE() FROM @TblJobCollection
							END
					END
			END
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

