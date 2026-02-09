

CREATE PROCEDURE [Beta_Usp_Career_IU_RCICandidate]
--================================================
--	Author		: Apeksha Patel
--	Created On	: 14/03/2019
--	Description	: Apply Without Regitration from RCI site.
/*
	Parameters	:exec Beta_Usp_Career_IU_RCICandidate 			
*/
--================================================
	@RCICandidateID int=0
	,@Email varchar(255)=null
	,@FileContent varbinary(max)=null
	,@FileType varchar(255)=null
	,@FileExtension varchar(10)=null
	,@FileName  varchar(300)=null
	,@RequirementID int=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@Email IS NOT NULL and @Email<>'')
				BEGIN
					IF Not EXISTS (SELECT 1 FROM RCICandidate WITH(NOLOCK) WHERE RCICandidateID=@RCICandidateID)
						BEGIN
							INSERT INTO [dbo].RCICandidate
							(
								 Email
								,FileContent
								,FileType
								,FileExtension
								,FileName
								,CreatedDate
							)
							VALUES
							(
								 @Email
								,@FileContent
								,@FileType
								,@FileExtension
								,RTRIM(LTRIM(Replace(@FileName,',','')))
								,getdate()
							)				
							SET @ID=IDENT_CURRENT('RCICandidate')	
							SET  @RCICandidateID=@ID 					
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].RCICandidate SET	
								 Email=@Email
								,FileContent=@FileContent
								,FileType=@FileType
								,FileExtension=@FileExtension
								,FileName=RTRIM(LTRIM(Replace(@FileName,',','')))
								WHERE RCICandidateID=@RCICandidateID
							SET @ID = @RCICandidateID
						END
					
				END

		
		if(@RequirementID is not null or @RequirementID<>0)
			begin
				
						IF (Not EXISTS (SELECT 1 FROM RCICandidateTxn WITH(NOLOCK) WHERE RCICandidateID=@RCICandidateID and RequirementID=@RequirementID)
							and EXISTS (SELECT 1 FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID)--check FK
							and EXISTS (SELECT 1 FROM RCICandidate WITH(NOLOCK) WHERE RCICandidateID=@RCICandidateID ))--check FK
							begin
								INSERT INTO [dbo].RCICandidateTxn
											(
												 RCICandidateID
												,RequirementID
											)
											VALUES
											(
												 @RCICandidateID
												,@RequirementID
											)	
								SET @ID=IDENT_CURRENT('RCICandidate')
								Select @ID	
							end	
						ELSE
							begin
								Select -1
							end					
			end

					
		
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

