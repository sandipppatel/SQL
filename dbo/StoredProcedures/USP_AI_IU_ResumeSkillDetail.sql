---ADD before Update 
--CREATE NONCLUSTERED INDEX Ix_SkillMaster_SkillName
--ON SkillMaster (SkillName)

--CREATE NONCLUSTERED INDEX Ix_SkillSource_ProcessedSkill
--ON SkillSource (ProcessedSkill)

CREATE PROCEDURE [USP_AI_IU_ResumeSkillDetail]

-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 25-11-2022
-- Description	: Insert/update/delete SkillDetail -for iud- will return list of Resume skill of individual candidate
/*
--Change History
--Sr,No         Name                   Date              CAB ID/Reason                       Changes 
	1)     Sunil Jadhav           26 Nov 2023      Updated logic To tunne the performance           to avoid unnessesory reads in where condition
    =============================================
 	Parameters	:	
EXEC	 [dbo].[usp_AI_IU_ResumeSkillDetail]
		@SkillDetailID = 2122845,
		@SkillsID = 844202,
		@SkillID = 30982,
		@SkillLevelID = 1,
		@LastUsed = 1998,
		@YearsUsed = 2.00,
		@ResumeID = 845900

---- Update History
Sr.		  UpdatedOn		        UpdatedBy		                       Desc
1		9/March/2023		Anugrah Shrivastava	          Commented usp_Resume_SkillDetail SP execution
2		31/July/2023		Anugrah Shrivastava			  Added query to insert into SkillSourceTxn
3		23/Aug/2023			Anugrah Shrivastava			  Added USP_AI_IU_SkillDetailPriorityLevel call for priority level

*/
	-- Add the parameters for the stored procedure here		
	     @SkillDetailID INT=0
		,@SkillsID INT=0--for Resume skill
		,@SkillID INT=0--from skillmaster 
		,@SkillLevelID INT=0
		,@SkillSourceID INT = 0
		,@LastUsed INT=null
		,@YearsUsed NUMERIC=null
		,@ResumeID INT=0
		,@SkillName Varchar(1000)
		,@PriorityLevel INT = 0
		,@UserID INT = 55
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	    DECLARE @ID INT=0 
		DECLARE @SkillMasterFK INT =0, @ResumeSkillsFK INT =0
	if(@LastUsed=0)
		begin
			set @LastUsed=null
		end
	-- check skill is exists


	IF (@SkillID=0 AND (@SkillName IS NOT NULL OR @SkillName<>'')  )
		BEGIN 
		   SELECT @SkillMasterFK =  SkillID FROM SkillMaster WITH(NOLOCK) WHERE SkillName=@SkillName
		   
		END 
	ELSE 
		BEGIN 
		   SET @SkillMasterFK =0 
		   
		END	

   IF (@ResumeID<>0 and( @SkillsID=0 OR @SkillsID IS NULL))
       BEGIN
          SELECT @ResumeSkillsFK = SkillsID FROM ResumeSkills WITH(NOLOCK) WHERE ResumeID=@ResumeID
       END  
   ELSE   
      BEGIN
        SET @ResumeSkillsFK=0 
      END


	IF (@SkillID=0 AND (@SkillName IS NOT NULL OR @SkillName<>''))
		BEGIN
			IF (@SkillMasterFK = 0)
				BEGIN
					INSERT INTO [dbo].SkillMaster (SkillName)
						VALUES (@SkillName)

					SET @SkillID = IDENT_CURRENT('SkillMaster')					

     IF @SkillSourceID = 0 or @SkillSourceID IS NULL Or @SkillSourceID =''
        BEGIN
        	SELECT TOP 1 @SkillDetailID= SkillDetailID  FROM [SkillDetail] WITH(NOLOCK) WHERE SkillsID = @SkillsID AND SkillID=@SkillID
        END
					IF @SkillSourceID > 0
					BEGIN
						INSERT INTO SkillSourceTxn (SkillID, SkillSourceID) VALUES (@SkillID, @SkillSourceID)
					END
				END
			ELSE
				BEGIN
					SELECT @SkillID	= @SkillMasterFK
				END
		END

	--inset for ResumeSkill(Need to add only once)
	IF(@ResumeID<>0 and( @SkillsID=0 OR @SkillsID IS NULL))
		BEGIN
			IF @ResumeSkillsFK=0 --CHECK FOR FK
				BEGIN
					INSERT INTO [dbo].[ResumeSkills](ResumeID)  
								VALUES (@ResumeID) 
					SET  @SkillsID=IDENT_CURRENT('ResumeSkills')
				END
			ELSE
				BEGIN
					SELECT @SkillsID = @ResumeSkillsFK 
				END
		END
	
	IF (@SkillsID <> 0 AND @SkillID <>0 AND EXISTS (SELECT 1 FROM SkillLevelMaster WITH(NOLOCK) WHERE SkillLevelID=@SkillLevelID))
		BEGIN

	SELECT TOP 1 @SkillDetailID= SkillDetailID  FROM [SkillDetail] WITH(NOLOCK) WHERE SkillsID = @SkillsID AND SkillID=@SkillID

			IF(@SkillDetailID=0 OR @SkillDetailID IS NULL)
				BEGIN
					INSERT INTO [dbo].[SkillDetail]
							(
								 SkillsID
								,SkillID
								,SkillLevelID
								,LastUsed
								,YearsUsed
							)
							VALUES
							(
								 @SkillsID
								,@SkillID
								,@SkillLevelID
								,@LastUsed
								,@YearsUsed
							)
					SET @ID=IDENT_CURRENT('SkillDetail')
				END
			ELSE
				BEGIN

						UPDATE [dbo].SkillDetail
								SET	SkillsID=@SkillsID
									,SkillID=@SkillID
									,SkillLevelID=@SkillLevelID
									,LastUsed=@LastUsed
									,YearsUsed=@YearsUsed
								WHERE SkillDetailID=@SkillDetailID
						SET @ID = @SkillDetailID
				END
			
		END
	
	IF(@ID <> 0 AND @ID IS NOT NULL AND @ID <>'' ) 
	BEGIN
		EXEC USP_AI_IU_SkillDetailPriorityLevel @ID, @PriorityLevel, @UserID
	END
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

