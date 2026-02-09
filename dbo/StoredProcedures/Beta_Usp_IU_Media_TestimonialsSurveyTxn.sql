CREATE PROCEDURE [Beta_Usp_IU_Media_TestimonialsSurveyTxn] 

/*
Author		:	SwetaRana
Created ON.	:	20-3-2020
Description :	Display testimonial on home page
Parameter	:	
				
				
*/

(@CandidateRepliedwithID         INT,
 @CompanyID                      INT,
 @MediaMasterID                  INT,
 @IsDisplayTestimonialOnHomePage BIT = 0)
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @MediaTypeMasterID INT= 5;
             DECLARE @MediaStatusID INT= 2;
             DECLARE @ClientName VARCHAR(100);
             DECLARE @JobTitle VARCHAR(100);
             DECLARE @Description VARCHAR(MAX);
             DECLARE @MediaID INT= 0;
             DECLARE @UserID INT= 0;
             IF(@MediaMasterID = 0
                AND @CandidateRepliedwithID > 0)
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM CandidateRepliedWith CRW WITH (NOLOCK)
                         WHERE CRW.CandidateRepliedWithID = @CandidateRepliedwithID
                               AND CompanyID = @CompanyID
                     )
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM TestimonialsSurveyTxn WITH (NOLOCK)
                                 WHERE CandidateRepliedWithID = @CandidateRepliedwithID
                             )
                                 BEGIN
                                     --GEt clientname,job title for Title in media master
                                     --Get UserID
                                     SELECT @ClientName = CM.ClientName,
                                            @JobTitle = JTM.JobTitleText,
                                            @Description = CRW.RepliedWithOtherText,
                                            @UserID =
                                     (
                                         SELECT TOP 1 UserID
                                         FROM UserMaster
                                         WHERE UserEmail = 'preyansh@rangam.com'
                                     )
                                     FROM CandidateRepliedWith CRW WITH (NOLOCK)
                                          LEFT JOIN RCCaseMaster RC WITH (NOLOCK) ON CRW.CaseMasterID = RC.CaseMasterID
                                          LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON RC.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                          LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                          LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                          LEFT JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                                          LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                          LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID
                                          LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
                                     WHERE CRW.CandidateRepliedWithID = @CandidateRepliedwithID
                                           AND CRW.CompanyID = @CompanyID;
                                     INSERT INTO [dbo].[MediaMaster]
                                     ([MediaTypeMasterID],
                                      [MediaStatusID],
                                      [Title],
                                      [Description],
                                      [MediaURL],
                                      [SortID],
                                      [PostedDate],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [ModifiedBy],
                                      [ModifiedDate],
                                      [IsPressDisplayOnHome],
                                      [IsTestimonialDisplayOnHomePage]
                                     )
                                     VALUES
                                     (@MediaTypeMasterID,
                                      @MediaStatusID,
                                      ISNULL(@JobTitle, '')+'-'+ISNULL(@ClientName, ''),
                                      ISNULL(@Description, ''),
                                      NULL,
                                      NULL,
                                      NULL,
                                      @UserID,
                                      GETDATE(),
                                      NULL,
                                      NULL,
                                      0,
                                      0
                                     );
                                     SET @MediaID = IDENT_CURRENT('MediaMaster');
                                     IF(@MediaID > 0)
                                         BEGIN
                                             INSERT INTO TestimonialsSurveyTxn
                                             (MediaMasterID,
                                              CandidateRepliedWithID
                                             )
                                             VALUES
                                             (@MediaID,
                                              @CandidateRepliedwithID
                                             );
                                         END;
                                 END;
                             ELSE
                                 BEGIN
                                     DECLARE @MID INT= 0;
                                     SET @MID =
                                     (
                                         SELECT MediaMasterID
                                         FROM TestimonialsSurveyTxn WITH (NOLOCK)
                                         WHERE CandidateRepliedWithID = @CandidateRepliedwithID
                                     );
                                     UPDATE MediaMaster
                                       SET
                                           IsTestimonialDisplayOnHomePage = @IsDisplayTestimonialOnHomePage
                                     WHERE MediaMasterID = @MID;
                                 END;
                         END;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0 AS SUCCESS;
         END CATCH;
     END;

GO

