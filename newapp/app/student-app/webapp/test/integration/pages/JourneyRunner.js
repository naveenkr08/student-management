sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"sa/studentapp/test/integration/pages/StudentList",
	"sa/studentapp/test/integration/pages/StudentObjectPage",
	"sa/studentapp/test/integration/pages/CourseObjectPage"
], function (JourneyRunner, StudentList, StudentObjectPage, CourseObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('sa/studentapp') + '/test/flp.html#app-preview',
        pages: {
			onTheStudentList: StudentList,
			onTheStudentObjectPage: StudentObjectPage,
			onTheCourseObjectPage: CourseObjectPage
        },
        async: true
    });

    return runner;
});

